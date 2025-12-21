//
//  UserAuthManager.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import Foundation
import SwiftUI
import Firebase
import FirebaseAuth

// MARK: - User Model
struct User: Codable, Identifiable, Hashable {
    let id: UUID
    let phoneNumber: String
    let isAdmin: Bool
    let isVerified: Bool
    let dateCreated: Date
    let lastLogin: Date
    
    init(phoneNumber: String) {
        self.id = UUID()
        self.phoneNumber = phoneNumber
        self.isAdmin = AdminConfig.isAdminPhoneNumber(phoneNumber)
        self.isVerified = false
        self.dateCreated = Date()
        self.lastLogin = Date()
    }
    
    init(phoneNumber: String, isAdmin: Bool, isVerified: Bool, dateCreated: Date, lastLogin: Date) {
        self.id = UUID()
        self.phoneNumber = phoneNumber
        self.isAdmin = isAdmin
        self.isVerified = isVerified
        self.dateCreated = dateCreated
        self.lastLogin = lastLogin
    }
    
    var displayName: String {
        return "User (\(phoneNumber.suffix(4)))"
    }
}

// MARK: - User Authentication Manager
class UserAuthManager: ObservableObject {
    static let shared = UserAuthManager()
    
    @Published var currentUser: User?
    @Published var isLoggedIn: Bool = false
    @Published var isAdmin: Bool = false
    @Published var hasCompletedVerification: Bool = false
    @Published var verificationId: String?
    
    private let auth = Auth.auth()
    private let firebaseService = FirebaseService.shared
    private let currentUserKey = "currentUser"
    private let verificationKey = "hasCompletedVerification"
    
    private init() {
        setupAuthStateListener()
        loadUserData()
        
        // For v1 testing: Auto-initialize test user if no user exists
        if currentUser == nil {
            initializeTestUser()
        }
    }
    
    // MARK: - Test User Initialization (for v1 testing without phone verification)
    private func initializeTestUser() {
        // Create a test user without phone verification
        let testPhoneNumber = "+15550000000" // Test phone number
        let user = User(phoneNumber: testPhoneNumber)
        currentUser = user
        isLoggedIn = true
        isAdmin = user.isAdmin
        hasCompletedVerification = true // Skip verification for testing
        saveUserData()
        print("✅ Test user initialized: \(user.displayName)")
    }
    
    // MARK: - Firebase Auth State Listener
    private func setupAuthStateListener() {
        _ = auth.addStateDidChangeListener { [weak self] _, user in
            DispatchQueue.main.async {
                if let firebaseUser = user {
                    self?.handleFirebaseUser(firebaseUser)
                } else {
                    self?.handleUserSignOut()
                }
            }
        }
    }
    
    private func handleFirebaseUser(_ firebaseUser: FirebaseAuth.User) {
        let phoneNumber = firebaseUser.phoneNumber ?? ""
        let isAdminUser = AdminConfig.adminPhoneNumbers.contains(phoneNumber)
        
        let user = User(
            phoneNumber: phoneNumber,
            isAdmin: isAdminUser,
            isVerified: true,
            dateCreated: firebaseUser.metadata.creationDate ?? Date(),
            lastLogin: firebaseUser.metadata.lastSignInDate ?? Date()
        )
        
        currentUser = user
        isLoggedIn = true
        isAdmin = user.isAdmin
        hasCompletedVerification = true
        
        saveUserData()
    }
    
    private func handleUserSignOut() {
        currentUser = nil
        isLoggedIn = false
        isAdmin = false
        hasCompletedVerification = false
        verificationId = nil
    }
    
    // MARK: - Authentication Flow
    func startVerification(phoneNumber: String) {
        // Create user with phone number
        let user = User(phoneNumber: phoneNumber)
        currentUser = user
        isAdmin = user.isAdmin
    }
    
    func logout() {
        do {
            try auth.signOut()
            // Firebase auth state listener will handle the rest
        } catch {
            print("Error signing out: \(error.localizedDescription)")
            // Fallback to manual logout
            handleUserSignOut()
            clearUserData()
        }
    }
    
    // MARK: - Firebase SMS Verification (Following Firebase Documentation)
    func sendSMSVerification(to phoneNumber: String, completion: @escaping (Bool) -> Void) {
        print("🔍 Starting SMS verification for: \(phoneNumber)")
        
        let formattedPhone = formatPhoneNumber(phoneNumber)
        print("🔍 Formatted phone: \(formattedPhone)")
        
        // Validate phone number format
        guard isValidPhoneNumber(formattedPhone) else {
            print("❌ Invalid phone number format")
            completion(false)
            return
        }
        
        print("✅ Phone number validation passed")
        
        // Check if APNs token is available
        if UIApplication.shared.isRegisteredForRemoteNotifications {
            print("✅ App is registered for remote notifications")
        } else {
            print("⚠️ App is not registered for remote notifications - this may cause issues")
        }
        
        // Get Phone Auth Provider
        let phoneProvider = PhoneAuthProvider.provider()
        print("🔍 Phone provider obtained")
        
        // Use the basic verifyPhoneNumber method as per Firebase documentation
        print("🔍 Calling verifyPhoneNumber...")
        
        // Add a delay to ensure Firebase is fully initialized and APNs token is set
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            // Check if Firebase Auth is ready
            guard Auth.auth().app != nil else {
                print("❌ Firebase Auth not initialized")
                completion(false)
                return
            }
            
            // Check if APNs token is available
            guard UIApplication.shared.isRegisteredForRemoteNotifications else {
                print("❌ APNs token not available")
                completion(false)
                return
            }
            
            // Additional check: ensure we wait for the APNs token to be processed
            print("🔍 Waiting for APNs token to be processed by Firebase...")
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.attemptSMSVerification(formattedPhone: formattedPhone, phoneProvider: phoneProvider, completion: completion)
            }
        }
    }
    
    private func attemptSMSVerification(formattedPhone: String, phoneProvider: PhoneAuthProvider, completion: @escaping (Bool) -> Void) {
        print("🔍 Attempting SMS verification with proper APNs token")
        
        // Try without UI delegate first
        phoneProvider.verifyPhoneNumber(formattedPhone, uiDelegate: nil) { [weak self] verificationID, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("❌ Error sending SMS: \(error.localizedDescription)")
                    print("❌ Error code: \(error._code)")
                    print("❌ Error domain: \(error._domain)")
                    
                    // Check if it's the notification forwarding error
                    if error._code == 17054 {
                        print("❌ This is the notification forwarding error - APNs token may not be properly set")
                        print("🔍 Trying alternative approach...")
                        
                        // Try with a custom UI delegate as fallback
                        let customUIDelegate = CustomAuthUIDelegate()
                        phoneProvider.verifyPhoneNumber(formattedPhone, uiDelegate: customUIDelegate) { [weak self] verificationID, error in
                            DispatchQueue.main.async {
                                if let error = error {
                                    print("❌ Error with custom UI delegate: \(error.localizedDescription)")
                                    completion(false)
                                    return
                                }
                                
                                guard let verificationID = verificationID else {
                                    print("❌ No verification ID returned with custom UI delegate")
                                    completion(false)
                                    return
                                }
                                
                                self?.verificationId = verificationID
                                print("✅ SMS sent successfully with custom UI delegate: \(verificationID)")
                                completion(true)
                            }
                        }
                        return
                    }
                    
                    completion(false)
                    return
                }
                
                guard let verificationID = verificationID else {
                    print("❌ No verification ID returned")
                    completion(false)
                    return
                }
                
                self?.verificationId = verificationID
                print("✅ SMS sent successfully with verification ID: \(verificationID)")
                completion(true)
            }
        }
    }
    
    private func isValidPhoneNumber(_ phone: String) -> Bool {
        // More comprehensive phone number validation
        let cleaned = phone.replacingOccurrences(of: "[^0-9+]", with: "", options: .regularExpression)
        return cleaned.count >= 10 && cleaned.hasPrefix("+") && cleaned.count <= 15
    }
    
    func verifySMSCode(_ code: String, completion: @escaping (Bool) -> Void) {
        guard let verificationId = verificationId else {
            print("❌ No verification ID available")
            completion(false)
            return
        }
        
        let phoneProvider = PhoneAuthProvider.provider()
        let credential = phoneProvider.credential(withVerificationID: verificationId, verificationCode: code)
        
        auth.signIn(with: credential) { result, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error verifying SMS code: \(error.localizedDescription)")
                    completion(false)
                    return
                }
                
                // Firebase auth state listener will handle the rest
                print("SMS code verified successfully")
                completion(true)
            }
        }
    }
    
    private func formatPhoneNumber(_ phoneNumber: String) -> String {
        let digits = phoneNumber.filter(\.isNumber)
        
        // For US phone numbers, automatically add +1
        if digits.count == 10 {
            return "+1\(digits)"
        } else if digits.hasPrefix("1") && digits.count == 11 {
            return "+\(digits)"
        } else if phoneNumber.hasPrefix("+") {
            return phoneNumber
        } else {
            // Default to +1 for any other format
            return "+1\(digits)"
        }
    }
    
    // MARK: - Data Persistence
    private func loadUserData() {
        // Load current user
        if let data = UserDefaults.standard.data(forKey: currentUserKey),
           let user = try? JSONDecoder().decode(User.self, from: data) {
            currentUser = user
            isLoggedIn = true
            isAdmin = user.isAdmin
        }
        
        // Load verification status
        hasCompletedVerification = UserDefaults.standard.bool(forKey: verificationKey)
    }
    
    private func saveUserData() {
        // Save current user
        if let user = currentUser,
           let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: currentUserKey)
        }
        
        // Save verification status
        UserDefaults.standard.set(hasCompletedVerification, forKey: verificationKey)
    } 
    
    private func clearUserData() {
        UserDefaults.standard.removeObject(forKey: currentUserKey)
        UserDefaults.standard.removeObject(forKey: verificationKey)
    }
}

// MARK: - Custom Auth UI Delegate
class CustomAuthUIDelegate: NSObject, AuthUIDelegate {
    func present(_ viewControllerToPresent: UIViewController, animated flag: Bool, completion: (() -> Void)? = nil) {
        print("🔍 CustomAuthUIDelegate.present called")
        
        // Get the current window and present the view controller
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first,
              let rootViewController = window.rootViewController else {
            print("❌ Failed to get root view controller for presentation")
            completion?()
            return
        }
        
        print("✅ Presenting view controller")
        rootViewController.present(viewControllerToPresent, animated: flag, completion: completion)
    }
    
    func dismiss(animated flag: Bool, completion: (() -> Void)? = nil) {
        print("🔍 CustomAuthUIDelegate.dismiss called")
        
        // Get the current window and dismiss
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first,
              let rootViewController = window.rootViewController else {
            print("❌ Failed to get root view controller for dismissal")
            completion?()
            return
        }
        
        rootViewController.dismiss(animated: flag, completion: completion)
    }
}

