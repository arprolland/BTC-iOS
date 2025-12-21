//
//  FirebaseService.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import Foundation
import Firebase
import FirebaseFirestore
import FirebaseAuth
import FirebaseMessaging
import FirebaseAnalytics

class FirebaseService: ObservableObject {
    static let shared = FirebaseService()
    
    private let db = Firestore.firestore()
    private let auth = Auth.auth()
    
    @Published var isConnected = false
    @Published var currentUser: FirebaseAuth.User?
    
    private init() {
        // Listen for auth state changes
        _ = auth.addStateDidChangeListener { [weak self] _, user in
            DispatchQueue.main.async {
                self?.currentUser = user
            }
        }
        
        // Check connection status
        checkConnection()
    }
    
    // MARK: - Connection Management
    private func checkConnection() {
        db.collection("test").document("connection").getDocument { [weak self] _, error in
            DispatchQueue.main.async {
                self?.isConnected = error == nil
            }
        }
    }
    
    // MARK: - Posts Management
    func savePost(_ post: Post) async throws {
        let postData: [String: Any] = [
            "id": post.id,
            "title": post.title,
            "category": post.category.rawValue,
            "content": post.content,
            "date": post.date,
            "timestamp": post.timestamp,
            "lastEdited": post.lastEdited ?? NSNull(),
            "createdAt": FieldValue.serverTimestamp()
        ]
        
        try await db.collection("posts").document("\(post.id)").setData(postData)
    }
    
    func loadPosts() async throws -> [Post] {
        let snapshot = try await db.collection("posts")
            .order(by: "timestamp", descending: true)
            .getDocuments()
        
        var posts: [Post] = []
        for document in snapshot.documents {
            let data = document.data()
            if let post = Post.fromFirestore(data) {
                posts.append(post)
            }
        }
        
        return posts
    }
    
    func updatePost(_ post: Post) async throws {
        let postData: [String: Any] = [
            "id": post.id,
            "title": post.title,
            "category": post.category.rawValue,
            "content": post.content,
            "date": post.date,
            "timestamp": post.timestamp,
            "lastEdited": post.lastEdited ?? NSNull(),
            "updatedAt": FieldValue.serverTimestamp()
        ]
        
        try await db.collection("posts").document("\(post.id)").setData(postData)
    }
    
    func deletePost(id: Int) async throws {
        try await db.collection("posts").document("\(id)").delete()
    }
    
    // MARK: - Maintenance Requests Management
    func saveMaintenanceRequest(_ request: MaintenanceRequest) async throws {
        let requestData: [String: Any] = [
            "id": request.id,
            "name": request.name,
            "phone": request.phone,
            "location": request.location,
            "issueType": request.issueType.rawValue,
            "priority": request.priority.rawValue,
            "description": request.description,
            "preferredTime": request.preferredTime.rawValue,
            "date": request.date,
            "timestamp": request.timestamp,
            "status": request.status.rawValue,
            "createdAt": FieldValue.serverTimestamp()
        ]
        
        try await db.collection("maintenanceRequests").document("\(request.id)").setData(requestData)
    }
    
    func loadMaintenanceRequests() async throws -> [MaintenanceRequest] {
        let snapshot = try await db.collection("maintenanceRequests")
            .order(by: "timestamp", descending: true)
            .getDocuments()
        
        var requests: [MaintenanceRequest] = []
        for document in snapshot.documents {
            let data = document.data()
            if let request = MaintenanceRequest.fromFirestore(data) {
                requests.append(request)
            }
        }
        
        return requests
    }
    
    func updateMaintenanceRequest(_ request: MaintenanceRequest) async throws {
        let requestData: [String: Any] = [
            "id": request.id,
            "name": request.name,
            "phone": request.phone,
            "location": request.location,
            "issueType": request.issueType.rawValue,
            "priority": request.priority.rawValue,
            "description": request.description,
            "preferredTime": request.preferredTime.rawValue,
            "date": request.date,
            "timestamp": request.timestamp,
            "status": request.status.rawValue,
            "updatedAt": FieldValue.serverTimestamp()
        ]
        
        try await db.collection("maintenanceRequests").document("\(request.id)").setData(requestData)
    }
    
    func deleteMaintenanceRequest(id: Int) async throws {
        try await db.collection("maintenanceRequests").document("\(id)").delete()
    }
    
    // MARK: - Real-time Listeners
    func listenToPosts(completion: @escaping ([Post]) -> Void) {
        db.collection("posts")
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else {
                    print("Error fetching posts: \(error?.localizedDescription ?? "Unknown error")")
                    return
                }
                
                var posts: [Post] = []
                for document in documents {
                    let data = document.data()
                    if let post = Post.fromFirestore(data) {
                        posts.append(post)
                    }
                }
                
                DispatchQueue.main.async {
                    completion(posts)
                }
            }
    }
    
    func listenToMaintenanceRequests(completion: @escaping ([MaintenanceRequest]) -> Void) {
        db.collection("maintenanceRequests")
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else {
                    print("Error fetching maintenance requests: \(error?.localizedDescription ?? "Unknown error")")
                    return
                }
                
                var requests: [MaintenanceRequest] = []
                for document in documents {
                    let data = document.data()
                    if let request = MaintenanceRequest.fromFirestore(data) {
                        requests.append(request)
                    }
                }
                
                DispatchQueue.main.async {
                    completion(requests)
                }
            }
    }
    
    // MARK: - Admin Management
    func isAdminPhoneNumber(_ phoneNumber: String) async throws -> Bool {
        let snapshot = try await db.collection("adminPhones")
            .whereField("phoneNumber", isEqualTo: phoneNumber)
            .limit(to: 1)
            .getDocuments()
        
        return !snapshot.documents.isEmpty
    }
    
    func addAdminPhoneNumber(_ phoneNumber: String) async throws {
        let adminData: [String: Any] = [
            "phoneNumber": phoneNumber,
            "addedAt": FieldValue.serverTimestamp(),
            "isActive": true
        ]
        
        try await db.collection("adminPhones").addDocument(data: adminData)
    }
    
    // MARK: - Push Notifications
    func sendPushNotification(to tokens: [String], title: String, body: String) async throws {
        // This would typically be done via Cloud Functions
        // For now, we'll implement a basic version
        let message: [String: Any] = [
            "tokens": tokens,
            "notification": [
                "title": title,
                "body": body
            ]
        ]
        
        // In a real implementation, this would call a Cloud Function
        print("Would send push notification: \(message)")
    }
    
    func registerForPushNotifications() async throws -> String {
        let token = try await Messaging.messaging().token()
        return token
    }
}