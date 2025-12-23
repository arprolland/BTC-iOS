//
//  UserAuthManager.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//  Optimized with cleaner authentication flow and better state management
//

import Foundation
import SwiftUI
import Firebase
import FirebaseAuth

// MARK: - Authentication State
enum AuthenticationState: Equatable {
    case unknown
    case unauthenticated
    case sendingCode
    case awaitingCode        // Waiting for user to enter verification code
    case verifyingCode
    case authenticated(User)
    
    var isAuthenticated: Bool {
        if case .authenticated = self { return true }
        return false
    }
    
    var isLoading: Bool {
        switch self {
        case .sendingCode, .verifyingCode:
            return true
        default:
            return false
        }
    }
}

// MARK: - User Authentication Manager
@MainActor
class UserAuthManager: ObservableObject {
    static let shared = UserAuthManager()
    
    // MARK: - Published Properties
    @Published private(set) var authState: AuthenticationState = .unknown
    @Published private(set) var currentUser: User?
    @Published private(set) var lastError: String?
    @Published private(set) var verificationId: String?
    
    // Computed properties
    var isAuthenticated: Bool { authState.isAuthenticated }
    var isAdmin: Bool { currentUser?.isAdmin ?? false }
    var isLoading: Bool { authState.isLoading }
    
    var hasCompletedVerification: Bool {
        if case .authenticated = authState { return true }
        return false
    }
    
    // MARK: - Dependencies
    private let firebaseService = FirebaseService.shared
    private let auth = Auth.auth()
    
    // MARK: - Storage Keys
    private enum StorageKeys {
        static let currentUser = "btc_auth_current_user"
        static let hasCompletedVerification = "btc_auth_verified"
    }
    
    // MARK: - Configuration
    #if DEBUG
    static let isTestMode = false // Set to false for production
    #else
    static let isTestMode = false
    #endif
    
    // MARK: - Initialization
    private init() {
        setupAuthStateListener()
        loadPersistedUser()
    }
    
    // MARK: - Auth State Listener
    private func setupAuthStateListener() {
        auth.addStateDidChangeListener { [weak self] _, firebaseUser in
            Task { @MainActor in
                if let firebaseUser = firebaseUser {
                    print("🔄 Auth state changed: User signed in - \(firebaseUser.uid)")
                    print("🔄 Phone number: \(firebaseUser.phoneNumber ?? "nil")")
                    await self?.handleFirebaseAuthentication(firebaseUser)
                } else if self?.authState != .unknown {
                    print("🔄 Auth state changed: User signed out")
                    self?.handleSignOut()
                }
            }
        }
    }
    
    private func handleFirebaseAuthentication(_ firebaseUser: FirebaseAuth.User) async {
        print("👤 Handling Firebase authentication...")
        let phoneNumber = firebaseUser.phoneNumber ?? ""
        
        // Check if user is admin
        var isAdmin = false
        do {
            isAdmin = try await firebaseService.isAdminPhoneNumber(phoneNumber)
            print("👤 Admin check from Firebase: \(isAdmin)")
        } catch {
            print("⚠️ Could not check admin status: \(error)")
            // Fall back to local check
            isAdmin = AdminConfig.isAdminPhoneNumber(phoneNumber)
            print("👤 Admin check from local config: \(isAdmin)")
        }
        
        let user = User(
            phoneNumber: phoneNumber,
            isAdmin: isAdmin,
            isVerified: true,
            dateCreated: firebaseUser.metadata.creationDate ?? Date(),
            lastLogin: Date()
        )
        
        currentUser = user
        authState = .authenticated(user)
        persistUser(user)
        print("✅ User authenticated: \(user.phoneNumber), isAdmin: \(user.isAdmin)")
        
        // Update user in Firebase
        try? await firebaseService.saveUser(user)
    }
    
    private func handleSignOut() {
        currentUser = nil
        authState = .unauthenticated
        verificationId = nil
        clearPersistedUser()
    }
    
    // MARK: - Phone Authentication
    func sendVerificationCode(to phoneNumber: String) async -> Bool {
        lastError = nil
        authState = .sendingCode
        
        let formattedPhone = formatPhoneNumber(phoneNumber)
        print("📱 Sending verification code to: \(formattedPhone)")
        
        guard isValidPhoneNumber(formattedPhone) else {
            lastError = "Please enter a valid phone number"
            authState = .unauthenticated
            print("❌ Invalid phone number format")
            return false
        }
        
        do {
            let id = try await firebaseService.sendVerificationCode(to: formattedPhone)
            verificationId = id
            authState = .awaitingCode  // Changed from .authenticating
            print("✅ Verification ID received: \(id)")
            return true
        } catch {
            lastError = parseAuthError(error)
            authState = .unauthenticated
            print("❌ Send verification error: \(error)")
            return false
        }
    }
    
    func verifyCode(_ code: String) async -> Bool {
        print("🔐 Verifying code: \(code)")
        print("🔐 Verification ID: \(String(describing: verificationId))")
        
        guard let verificationId = verificationId else {
            lastError = "No verification in progress"
            print("❌ No verification ID stored!")
            return false
        }
        
        guard code.count == 6, code.allSatisfy({ $0.isNumber }) else {
            lastError = "Please enter a valid 6-digit code"
            print("❌ Invalid code format")
            return false
        }
        
        lastError = nil
        authState = .verifyingCode
        
        do {
            print("🔐 Calling Firebase verifyCode...")
            let user = try await firebaseService.verifyCode(code, verificationID: verificationId)
            print("✅ Firebase verification successful! User: \(user.uid)")
            // Auth state listener will handle the rest
            return true
        } catch {
            lastError = parseAuthError(error)
            authState = .awaitingCode  // Changed from .authenticating
            print("❌ Verification error: \(error)")
            return false
        }
    }
    
    func signOut() {
        do {
            try firebaseService.signOut()
        } catch {
            print("❌ Error signing out: \(error)")
        }
        handleSignOut()
    }
    
    // MARK: - Test Mode (for development without phone auth)
    func signInAsTestUser(isAdmin: Bool = false) {
        guard Self.isTestMode else {
            print("⚠️ Test mode is disabled")
            return
        }
        
        let testPhone = isAdmin ? "+15550000001" : "+15550000000"
        let user = User(
            phoneNumber: testPhone,
            isAdmin: isAdmin,
            isVerified: true
        )
        
        currentUser = user
        authState = .authenticated(user)
        persistUser(user)
    }
    
    // MARK: - Helper Methods
    private func formatPhoneNumber(_ phoneNumber: String) -> String {
        let digits = phoneNumber.filter { $0.isNumber }
        
        // Already has country code
        if phoneNumber.hasPrefix("+") {
            return phoneNumber.filter { $0.isNumber || $0 == "+" }
        }
        
        // US number without country code
        if digits.count == 10 {
            return "+1\(digits)"
        }
        
        // Has country code but missing +
        if digits.count == 11 && digits.hasPrefix("1") {
            return "+\(digits)"
        }
        
        // Default to adding +1
        return "+1\(digits)"
    }
    
    private func isValidPhoneNumber(_ phone: String) -> Bool {
        let cleaned = phone.filter { $0.isNumber || $0 == "+" }
        return cleaned.hasPrefix("+") && cleaned.count >= 11 && cleaned.count <= 15
    }
    
    private func parseAuthError(_ error: Error) -> String {
        let nsError = error as NSError
        
        switch nsError.code {
        case AuthErrorCode.invalidPhoneNumber.rawValue:
            return "Invalid phone number format"
        case AuthErrorCode.quotaExceeded.rawValue:
            return "Too many requests. Please try again later"
        case AuthErrorCode.invalidVerificationCode.rawValue:
            return "Invalid verification code"
        case AuthErrorCode.sessionExpired.rawValue:
            return "Verification session expired. Please request a new code"
        case AuthErrorCode.networkError.rawValue:
            return "Network error. Please check your connection"
        case 17054: // Missing APNs token error
            return "Push notifications not configured. Please try again"
        default:
            return error.localizedDescription
        }
    }
    
    // MARK: - Persistence
    private func loadPersistedUser() {
        if let data = UserDefaults.standard.data(forKey: StorageKeys.currentUser),
           let user = try? JSONDecoder().decode(User.self, from: data) {
            currentUser = user
            
            // If we have a persisted user but Firebase auth is not active,
            // set to authenticated for offline access
            if auth.currentUser == nil && Self.isTestMode {
                authState = .authenticated(user)
            } else if auth.currentUser == nil {
                authState = .unauthenticated
            }
        } else {
            authState = .unauthenticated
        }
    }
    
    private func persistUser(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: StorageKeys.currentUser)
            UserDefaults.standard.set(true, forKey: StorageKeys.hasCompletedVerification)
        }
    }
    
    private func clearPersistedUser() {
        UserDefaults.standard.removeObject(forKey: StorageKeys.currentUser)
        UserDefaults.standard.removeObject(forKey: StorageKeys.hasCompletedVerification)
    }
}

// MARK: - Admin Configuration (Local Fallback)
struct AdminConfig {
    // Local fallback admin phone numbers
    // In production, this should be loaded from Firebase
    private static let localAdminPhoneNumbers: Set<String> = [
        "+1234567890",  // Replace with actual admin numbers
        "+1234567891"
    ]
    
    static func isAdminPhoneNumber(_ phoneNumber: String) -> Bool {
        // Normalize phone number for comparison
        let normalized = phoneNumber.filter { $0.isNumber || $0 == "+" }
        return localAdminPhoneNumbers.contains(normalized)
    }
    
    static var formattedAdminNumbers: [String] {
        Array(localAdminPhoneNumbers).sorted()
    }
}
