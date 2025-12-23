//
//  FirebaseService.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//  Optimized with better error handling and async/await patterns
//

import Foundation
import Firebase
import FirebaseFirestore
import FirebaseAuth
import FirebaseMessaging
import FirebaseAnalytics

// MARK: - Firebase Service
@MainActor
class FirebaseService: ObservableObject {
    static let shared = FirebaseService()
    
    private let db = Firestore.firestore()
    private let auth = Auth.auth()
    
    @Published private(set) var isConnected = false
    @Published private(set) var currentFirebaseUser: FirebaseAuth.User?
    
    // Collection names as constants
    private enum Collections {
        static let posts = "posts"
        static let maintenanceRequests = "maintenanceRequests"
        static let users = "users"
        static let adminPhones = "adminPhones"
        static let settings = "settings"
    }
    
    // Listeners for cleanup
    private var postsListener: ListenerRegistration?
    private var maintenanceListener: ListenerRegistration?
    private var authStateHandle: AuthStateDidChangeListenerHandle?
    
    private init() {
        setupAuthStateListener()
        Task {
            await checkConnection()
        }
    }
    
    // MARK: - Connection Management
    private func checkConnection() async {
        do {
            _ = try await db.collection("_connection_test").document("test").getDocument()
            isConnected = true
        } catch {
            isConnected = false
            print("⚠️ Firebase connection check failed: \(error.localizedDescription)")
        }
    }
    
    private func setupAuthStateListener() {
        authStateHandle = auth.addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                self?.currentFirebaseUser = user
            }
        }
    }
    
    // MARK: - Listener Management
    func removeAllListeners() {
        print("🔌 Removing all Firebase listeners...")
        postsListener?.remove()
        maintenanceListener?.remove()
        if let handle = authStateHandle {
            auth.removeStateDidChangeListener(handle)
        }
        postsListener = nil
        maintenanceListener = nil
        authStateHandle = nil
    }
    
    // MARK: - Posts Management
    func savePost(_ post: Post) async throws {
        var postData = post.toFirestore()
        postData["createdAt"] = FieldValue.serverTimestamp()
        
        try await db.collection(Collections.posts)
            .document("\(post.id)")
            .setData(postData)
    }
    
    func loadPosts() async throws -> [Post] {
        let snapshot = try await db.collection(Collections.posts)
            .order(by: "timestamp", descending: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { Post.fromFirestore($0.data()) }
    }
    
    func updatePost(_ post: Post) async throws {
        var postData = post.toFirestore()
        postData["updatedAt"] = FieldValue.serverTimestamp()
        
        try await db.collection(Collections.posts)
            .document("\(post.id)")
            .setData(postData, merge: true)
    }
    
    func deletePost(id: Int) async throws {
        try await db.collection(Collections.posts)
            .document("\(id)")
            .delete()
    }
    
    func listenToPosts(completion: @escaping ([Post]) -> Void) {
        postsListener?.remove()
        
        print("👂 Starting posts listener...")
        
        postsListener = db.collection(Collections.posts)
            .order(by: "timestamp", descending: true)
            .addSnapshotListener(includeMetadataChanges: false) { snapshot, error in
                if let error = error {
                    print("❌ Error fetching posts: \(error.localizedDescription)")
                    return
                }
                
                guard let snapshot = snapshot else {
                    print("⚠️ No snapshot received")
                    completion([])
                    return
                }
                
                // Log what changed
                print("📨 Posts snapshot received - \(snapshot.documents.count) docs, from cache: \(snapshot.metadata.isFromCache)")
                
                for change in snapshot.documentChanges {
                    switch change.type {
                    case .added:
                        print("   ➕ Added: \(change.document.documentID)")
                    case .modified:
                        print("   ✏️ Modified: \(change.document.documentID)")
                    case .removed:
                        print("   🗑️ Removed: \(change.document.documentID)")
                    }
                }
                
                let posts = snapshot.documents.compactMap { Post.fromFirestore($0.data()) }
                completion(posts)
            }
    }
    
    // MARK: - Maintenance Requests Management
    func saveMaintenanceRequest(_ request: MaintenanceRequest) async throws {
        var requestData = request.toFirestore()
        requestData["createdAt"] = FieldValue.serverTimestamp()
        
        try await db.collection(Collections.maintenanceRequests)
            .document("\(request.id)")
            .setData(requestData)
    }
    
    func loadMaintenanceRequests() async throws -> [MaintenanceRequest] {
        let snapshot = try await db.collection(Collections.maintenanceRequests)
            .order(by: "timestamp", descending: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { MaintenanceRequest.fromFirestore($0.data()) }
    }
    
    func updateMaintenanceRequest(_ request: MaintenanceRequest) async throws {
        var requestData = request.toFirestore()
        requestData["updatedAt"] = FieldValue.serverTimestamp()
        
        try await db.collection(Collections.maintenanceRequests)
            .document("\(request.id)")
            .setData(requestData, merge: true)
    }
    
    func deleteMaintenanceRequest(id: Int) async throws {
        try await db.collection(Collections.maintenanceRequests)
            .document("\(id)")
            .delete()
    }
    
    func listenToMaintenanceRequests(completion: @escaping ([MaintenanceRequest]) -> Void) {
        maintenanceListener?.remove()
        
        maintenanceListener = db.collection(Collections.maintenanceRequests)
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("❌ Error fetching maintenance requests: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion([])
                    return
                }
                
                let requests = documents.compactMap { MaintenanceRequest.fromFirestore($0.data()) }
                completion(requests)
            }
    }
    
    // MARK: - User Management
    func saveUser(_ user: User) async throws {
        var userData = user.toFirestore()
        userData["updatedAt"] = FieldValue.serverTimestamp()
        
        try await db.collection(Collections.users)
            .document(user.id.uuidString)
            .setData(userData, merge: true)
    }
    
    func loadUser(id: String) async throws -> User? {
        let document = try await db.collection(Collections.users)
            .document(id)
            .getDocument()
        
        guard let data = document.data() else { return nil }
        return User.fromFirestore(data)
    }
    
    func loadUserByPhone(_ phoneNumber: String) async throws -> User? {
        let snapshot = try await db.collection(Collections.users)
            .whereField("phoneNumber", isEqualTo: phoneNumber)
            .limit(to: 1)
            .getDocuments()
        
        guard let data = snapshot.documents.first?.data() else { return nil }
        return User.fromFirestore(data)
    }
    
    // MARK: - Admin Management
    func isAdminPhoneNumber(_ phoneNumber: String) async throws -> Bool {
        // First check the adminPhones collection in Firebase
        let snapshot = try await db.collection(Collections.adminPhones)
            .whereField("phoneNumber", isEqualTo: phoneNumber)
            .whereField("isActive", isEqualTo: true)
            .limit(to: 1)
            .getDocuments()
        
        return !snapshot.documents.isEmpty
    }
    
    func getAdminPhoneNumbers() async throws -> [String] {
        let snapshot = try await db.collection(Collections.adminPhones)
            .whereField("isActive", isEqualTo: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { $0.data()["phoneNumber"] as? String }
    }
    
    func addAdminPhoneNumber(_ phoneNumber: String, addedBy: String? = nil) async throws {
        let adminData: [String: Any] = [
            "phoneNumber": phoneNumber,
            "addedAt": FieldValue.serverTimestamp(),
            "addedBy": addedBy ?? "system",
            "isActive": true
        ]
        
        try await db.collection(Collections.adminPhones).addDocument(data: adminData)
    }
    
    func removeAdminPhoneNumber(_ phoneNumber: String) async throws {
        let snapshot = try await db.collection(Collections.adminPhones)
            .whereField("phoneNumber", isEqualTo: phoneNumber)
            .getDocuments()
        
        for document in snapshot.documents {
            try await document.reference.updateData(["isActive": false])
        }
    }
    
    // MARK: - FCM Token Management
    func saveFCMToken(_ token: String, userId: String) async throws {
        let tokenData: [String: Any] = [
            "token": token,
            "userId": userId,
            "updatedAt": FieldValue.serverTimestamp(),
            "platform": "iOS"
        ]
        
        try await db.collection("fcmTokens")
            .document(userId)
            .setData(tokenData, merge: true)
    }
    
    func getFCMTokens(forUserIds userIds: [String]) async throws -> [String] {
        guard !userIds.isEmpty else { return [] }
        
        let snapshot = try await db.collection("fcmTokens")
            .whereField("userId", in: userIds)
            .getDocuments()
        
        return snapshot.documents.compactMap { $0.data()["token"] as? String }
    }
    
    func getAdminFCMTokens() async throws -> [String] {
        // Get all admin phone numbers
        let adminPhones = try await getAdminPhoneNumbers()
        
        // Get users with those phone numbers
        var adminUserIds: [String] = []
        for phone in adminPhones {
            if let user = try await loadUserByPhone(phone) {
                adminUserIds.append(user.id.uuidString)
            }
        }
        
        // Get FCM tokens for those users
        return try await getFCMTokens(forUserIds: adminUserIds)
    }
    
    // MARK: - Analytics
    func logEvent(_ name: String, parameters: [String: Any]? = nil) {
        Analytics.logEvent(name, parameters: parameters)
    }
    
    // MARK: - Batch Operations
    func batchUpdateMaintenanceStatus(requestIds: [Int], status: RequestStatus) async throws {
        let batch = db.batch()
        
        for id in requestIds {
            let ref = db.collection(Collections.maintenanceRequests).document("\(id)")
            batch.updateData([
                "status": status.rawValue,
                "updatedAt": FieldValue.serverTimestamp()
            ], forDocument: ref)
        }
        
        try await batch.commit()
    }
    
    // MARK: - App Settings Management
    func getAppSettings() async throws -> [String: Any]? {
        let document = try await db.collection(Collections.settings).document("app").getDocument()
        return document.data()
    }
    
    func saveAppSettings(_ settings: [String: Any]) async throws {
        var data = settings
        data["updatedAt"] = FieldValue.serverTimestamp()
        try await db.collection(Collections.settings).document("app").setData(data, merge: true)
    }
    
    // MARK: - Admin Phone Management
    func getAdminPhones() async throws -> [String] {
        let snapshot = try await db.collection(Collections.adminPhones).getDocuments()
        return snapshot.documents.compactMap { doc -> String? in
            // The document ID is the phone number (with + replaced by _)
            let phoneId = doc.documentID
            // Convert back from Firestore-safe ID to phone number
            return phoneId.replacingOccurrences(of: "_", with: "+")
        }
    }
    
    func addAdminPhone(_ phone: String) async throws {
        // Firestore document IDs can't contain certain characters, so we sanitize
        let safeId = phone.replacingOccurrences(of: "+", with: "_")
        try await db.collection(Collections.adminPhones).document(safeId).setData([
            "phone": phone,
            "addedAt": FieldValue.serverTimestamp()
        ])
    }
    
    func removeAdminPhone(_ phone: String) async throws {
        let safeId = phone.replacingOccurrences(of: "+", with: "_")
        try await db.collection(Collections.adminPhones).document(safeId).delete()
    }
}

// MARK: - Phone Authentication Extension
extension FirebaseService {
    
    func sendVerificationCode(to phoneNumber: String) async throws -> String {
        return try await withCheckedThrowingContinuation { continuation in
            PhoneAuthProvider.provider().verifyPhoneNumber(phoneNumber, uiDelegate: nil) { verificationID, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let verificationID = verificationID else {
                    continuation.resume(throwing: AppError.authenticationError("No verification ID returned"))
                    return
                }
                
                continuation.resume(returning: verificationID)
            }
        }
    }
    
    func verifyCode(_ code: String, verificationID: String) async throws -> FirebaseAuth.User {
        let credential = PhoneAuthProvider.provider().credential(
            withVerificationID: verificationID,
            verificationCode: code
        )
        
        let result = try await auth.signIn(with: credential)
        return result.user
    }
    
    func signOut() throws {
        try auth.signOut()
    }
}
