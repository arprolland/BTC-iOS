//
//  DataManager.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import Foundation
import SwiftUI
import Firebase
import FirebaseFirestore

class DataManager: ObservableObject {
    static let shared = DataManager()
    
    @Published var posts: [Post] = []
    @Published var maintenanceRequests: [MaintenanceRequest] = []
    @Published var isAdminLoggedIn: Bool = false
    @Published var currentUser: User?
    @Published var isFirebaseConnected = false
    
    private let firebaseService = FirebaseService.shared
    private let postsKey = "messageBoardPosts"
    private let maintenanceKey = "maintenanceRequests"
    private let adminKey = "adminLoggedIn"
    
    private init() {
        setupFirebaseListeners()
        loadData()
        createSampleDataIfNeeded()
    }
    
    // MARK: - Firebase Setup
    private func setupFirebaseListeners() {
        // Listen for Firebase connection status
        firebaseService.$isConnected
            .assign(to: &$isFirebaseConnected)
        
        // Set up real-time listeners for posts
        firebaseService.listenToPosts { [weak self] posts in
            DispatchQueue.main.async {
                self?.posts = posts
            }
        }
        
        // Set up real-time listeners for maintenance requests
        firebaseService.listenToMaintenanceRequests { [weak self] requests in
            DispatchQueue.main.async {
                self?.maintenanceRequests = requests
            }
        }
    }
    
    // MARK: - Data Loading & Saving
    private func loadData() {
        if isFirebaseConnected {
            loadFromFirebase()
        } else {
            loadFromLocalStorage()
        }
    }
    
    private func loadFromFirebase() {
        Task {
            do {
                let firebasePosts = try await firebaseService.loadPosts()
                let firebaseRequests = try await firebaseService.loadMaintenanceRequests()
                
                await MainActor.run {
                    self.posts = firebasePosts
                    self.maintenanceRequests = firebaseRequests
                }
            } catch {
                print("Error loading from Firebase: \(error)")
                // Fallback to local storage
                loadFromLocalStorage()
            }
        }
    }
    
    private func loadFromLocalStorage() {
        loadPosts()
        loadMaintenanceRequests()
        loadAdminStatus()
    }
    
    private func loadPosts() {
        if let data = UserDefaults.standard.data(forKey: postsKey),
           let decodedPosts = try? JSONDecoder().decode([Post].self, from: data) {
            posts = decodedPosts
        }
    }
    
    private func loadMaintenanceRequests() {
        if let data = UserDefaults.standard.data(forKey: maintenanceKey),
           let decodedRequests = try? JSONDecoder().decode([MaintenanceRequest].self, from: data) {
            maintenanceRequests = decodedRequests
        }
    }
    
    private func loadAdminStatus() {
        isAdminLoggedIn = UserDefaults.standard.bool(forKey: adminKey)
    }
    
    private func savePosts() {
        if let encoded = try? JSONEncoder().encode(posts) {
            UserDefaults.standard.set(encoded, forKey: postsKey)
        }
    }
    
    private func saveMaintenanceRequests() {
        if let encoded = try? JSONEncoder().encode(maintenanceRequests) {
            UserDefaults.standard.set(encoded, forKey: maintenanceKey)
        }
    }
    
    private func saveAdminStatus() {
        UserDefaults.standard.set(isAdminLoggedIn, forKey: adminKey)
    }
    
    // MARK: - Sample Data
    private func createSampleDataIfNeeded() {
        if posts.isEmpty {
            let samplePosts = [
                Post(
                    id: 1,
                    title: "Welcome to the Community Message Board!",
                    category: .announcement,
                    content: "This is your new community message board. Administrators can post announcements, updates, requests, and events here. Residents can submit maintenance requests through the maintenance page."
                ),
                Post(
                    id: 2,
                    title: "Pool Maintenance Schedule",
                    category: .update,
                    content: "The pool will be closed for maintenance every Tuesday from 6 AM to 10 AM. We apologize for any inconvenience."
                )
            ]
            posts = samplePosts
            savePosts()
        }
        
        if maintenanceRequests.isEmpty {
            let sampleRequests = [
                MaintenanceRequest(
                    id: 1,
                    name: "John Smith",
                    phone: "(555) 123-4567",
                    location: "Unit 101",
                    issueType: .plumbing,
                    priority: .high,
                    description: "Kitchen sink is leaking under the cabinet. Water is pooling on the floor and causing damage to the cabinet.",
                    preferredTime: .morning
                ),
                MaintenanceRequest(
                    id: 2,
                    name: "Sarah Johnson",
                    phone: "(555) 987-6543",
                    location: "Unit 205",
                    issueType: .hvac,
                    priority: .medium,
                    description: "Air conditioning unit is not cooling properly. It's making strange noises and the temperature is not reaching the set point.",
                    preferredTime: .afternoon
                ),
                MaintenanceRequest(
                    id: 3,
                    name: "Mike Davis",
                    phone: "(555) 456-7890",
                    location: "Unit 312",
                    issueType: .electrical,
                    priority: .emergency,
                    description: "Power outlet in the living room is sparking and smoking. Need immediate attention for safety.",
                    preferredTime: .anytime
                ),
                MaintenanceRequest(
                    id: 4,
                    name: "Lisa Wilson",
                    phone: "(555) 234-5678",
                    location: "Unit 108",
                    issueType: .plumbing,
                    priority: .medium,
                    description: "Toilet was running continuously. Fixed by replacing the flapper valve.",
                    preferredTime: .afternoon
                ),
                MaintenanceRequest(
                    id: 5,
                    name: "Robert Brown",
                    phone: "(555) 345-6789",
                    location: "Unit 203",
                    issueType: .hvac,
                    priority: .low,
                    description: "Thermostat was not responding. Replaced batteries and recalibrated.",
                    preferredTime: .morning
                )
            ]
            maintenanceRequests = sampleRequests
            
            // Set different statuses for demonstration
            if let index2 = maintenanceRequests.firstIndex(where: { $0.id == 2 }) {
                maintenanceRequests[index2].status = .inProgress
            }
            if let index4 = maintenanceRequests.firstIndex(where: { $0.id == 4 }) {
                maintenanceRequests[index4].status = .completed
            }
            if let index5 = maintenanceRequests.firstIndex(where: { $0.id == 5 }) {
                maintenanceRequests[index5].status = .completed
            }
            
            saveMaintenanceRequests()
        }
    }
    
    // MARK: - Post Management
    func addPost(_ post: Post) {
        posts.insert(post, at: 0)
        
        // Save to Firebase if connected, otherwise save locally
        if isFirebaseConnected {
            Task {
                do {
                    try await firebaseService.savePost(post)
                } catch {
                    print("Error saving post to Firebase: \(error)")
                    // Fallback to local storage
                    savePosts()
                }
            }
        } else {
            savePosts()
        }
        
        // Send notification to all users when admin creates a new post
        // Only send if admin is logged in (meaning it's an admin creating the post)
        if isAdminLoggedIn {
            NotificationManager.shared.sendNewPostNotification()
        }
    }
    
    func updatePost(_ post: Post) {
        if let index = posts.firstIndex(where: { $0.id == post.id }) {
            var updatedPost = post
            updatedPost.lastEdited = DateFormatter.postDateFormatter.string(from: Date())
            posts[index] = updatedPost
            
            // Save to Firebase if connected, otherwise save locally
            if isFirebaseConnected {
                Task {
                    do {
                        try await firebaseService.updatePost(updatedPost)
                    } catch {
                        print("Error updating post in Firebase: \(error)")
                        // Fallback to local storage
                        savePosts()
                    }
                }
            } else {
                savePosts()
            }
        }
    }
    
    func deletePost(id: Int) {
        posts.removeAll { $0.id == id }
        
        // Delete from Firebase if connected, otherwise save locally
        if isFirebaseConnected {
            Task {
                do {
                    try await firebaseService.deletePost(id: id)
                } catch {
                    print("Error deleting post from Firebase: \(error)")
                    // Fallback to local storage
                    savePosts()
                }
            }
        } else {
            savePosts()
        }
    }
    
    // MARK: - Maintenance Request Management
    func addMaintenanceRequest(_ request: MaintenanceRequest) {
        maintenanceRequests.insert(request, at: 0)
        
        // Save to Firebase if connected, otherwise save locally
        if isFirebaseConnected {
            Task {
                do {
                    try await firebaseService.saveMaintenanceRequest(request)
                } catch {
                    print("Error saving maintenance request to Firebase: \(error)")
                    // Fallback to local storage
                    saveMaintenanceRequests()
                }
            }
        } else {
            saveMaintenanceRequests()
        }
        
        // Send notification to all admins when user submits a maintenance request
        // Only send if admin is NOT logged in (meaning it's a regular user submitting)
        if !isAdminLoggedIn {
            NotificationManager.shared.sendMaintenanceRequestNotification()
        }
    }
    
    func updateMaintenanceRequest(_ request: MaintenanceRequest) {
        if let index = maintenanceRequests.firstIndex(where: { $0.id == request.id }) {
            maintenanceRequests[index] = request
            
            // Save to Firebase if connected, otherwise save locally
            if isFirebaseConnected {
                Task {
                    do {
                        try await firebaseService.updateMaintenanceRequest(request)
                    } catch {
                        print("Error updating maintenance request in Firebase: \(error)")
                        // Fallback to local storage
                        saveMaintenanceRequests()
                    }
                }
            } else {
                saveMaintenanceRequests()
            }
        }
    }
    
    func deleteMaintenanceRequest(id: Int) {
        maintenanceRequests.removeAll { $0.id == id }
        
        // Delete from Firebase if connected, otherwise save locally
        if isFirebaseConnected {
            Task {
                do {
                    try await firebaseService.deleteMaintenanceRequest(id: id)
                } catch {
                    print("Error deleting maintenance request from Firebase: \(error)")
                    // Fallback to local storage
                    saveMaintenanceRequests()
                }
            }
        } else {
            saveMaintenanceRequests()
        }
    }
    
    // MARK: - Admin Management (Now handled by UserAuthManager)
    func logoutAdmin() {
        isAdminLoggedIn = false
        saveAdminStatus()
    }
    
    // MARK: - User Management Integration
    func setCurrentUser(_ user: User) {
        currentUser = user
        isAdminLoggedIn = user.isAdmin
    }
    
    func clearCurrentUser() {
        currentUser = nil
        isAdminLoggedIn = false
    }
    
    // MARK: - Utility Functions
    func refreshData() {
        loadData()
    }
    
    func clearAllData() {
        posts.removeAll()
        maintenanceRequests.removeAll()
        isAdminLoggedIn = false
        savePosts()
        saveMaintenanceRequests()
        saveAdminStatus()
    }
}

