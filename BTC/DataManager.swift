//
//  DataManager.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//  Optimized with cleaner state management and better Firebase integration
//

import Foundation
import SwiftUI
import Combine

@MainActor
class DataManager: ObservableObject {
    static let shared = DataManager()
    
    // MARK: - Published Properties
    @Published private(set) var posts: [Post] = []
    @Published private(set) var maintenanceRequests: [MaintenanceRequest] = []
    @Published private(set) var isLoading = false
    @Published private(set) var lastError: AppError?
    @Published var currentUser: User?
    @Published private(set) var appSettings: AppSettings = .default
    
    // Computed properties
    var isAdminLoggedIn: Bool {
        currentUser?.isAdmin ?? false
    }
    
    var isFirebaseConnected: Bool {
        firebaseService.isConnected
    }
    
    // MARK: - Dependencies
    private let firebaseService = FirebaseService.shared
    private let notificationManager = NotificationManager.shared
    
    // MARK: - Storage Keys
    private enum StorageKeys {
        static let posts = "btc_posts"
        static let maintenanceRequests = "btc_maintenance_requests"
        static let currentUser = "btc_current_user"
        static let appSettings = "btc_app_settings"
    }
    
    // MARK: - Initialization
    private init() {
        loadFromLocalStorage()
        // Don't setup listeners here - wait for authentication
    }
    
    // MARK: - Firebase Listeners
    func setupFirebaseListeners() {
        print("🔄 Setting up Firebase listeners...")
        
        firebaseService.listenToPosts { [weak self] posts in
            print("📬 DataManager received \(posts.count) posts callback")
            Task { @MainActor in
                guard let self = self else {
                    print("⚠️ Self is nil in posts callback")
                    return
                }
                print("📬 Updating posts array on MainActor")
                self.posts = posts
                self.savePostsLocally()
            }
        }
        
        firebaseService.listenToMaintenanceRequests { [weak self] requests in
            print("📬 DataManager received \(requests.count) maintenance requests callback")
            Task { @MainActor in
                guard let self = self else { return }
                self.maintenanceRequests = requests
                self.saveMaintenanceRequestsLocally()
            }
        }
    }
    
    func reconnectListeners() {
        print("🔄 Reconnecting Firebase listeners...")
        setupFirebaseListeners()
        
        // Also refresh data
        Task {
            await loadInitialData()
        }
    }
    
    // MARK: - Data Loading
    private func loadInitialData() async {
        guard isFirebaseConnected else {
            createSampleDataIfNeeded()
            return
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            async let postsTask = firebaseService.loadPosts()
            async let requestsTask = firebaseService.loadMaintenanceRequests()
            
            let (loadedPosts, loadedRequests) = try await (postsTask, requestsTask)
            
            posts = loadedPosts
            maintenanceRequests = loadedRequests
            
            // Create sample data if still empty
            if posts.isEmpty {
                createSampleDataIfNeeded()
            }
        } catch {
            lastError = .firebaseError(error.localizedDescription)
            print("❌ Error loading initial data: \(error)")
            createSampleDataIfNeeded()
        }
    }
    
    func refreshData() async {
        await loadInitialData()
    }
    
    // MARK: - Post Management
    func addPost(_ post: Post) {
        // Add locally first for immediate UI update
        posts.insert(post, at: 0)
        savePostsLocally()
        
        // Save to Firebase
        Task {
            do {
                try await firebaseService.savePost(post)
                
                // Send notification to all users
                if isAdminLoggedIn {
                    notificationManager.sendNewPostNotification()
                }
            } catch {
                lastError = .firebaseError(error.localizedDescription)
                print("❌ Error saving post to Firebase: \(error)")
            }
        }
    }
    
    func updatePost(_ post: Post) {
        guard let index = posts.firstIndex(where: { $0.id == post.id }) else { return }
        
        var updatedPost = post
        updatedPost.lastEdited = DateFormatter.appDateFormatter.string(from: Date())
        
        posts[index] = updatedPost
        savePostsLocally()
        
        Task {
            do {
                try await firebaseService.updatePost(updatedPost)
            } catch {
                lastError = .firebaseError(error.localizedDescription)
                print("❌ Error updating post: \(error)")
            }
        }
    }
    
    func deletePost(id: Int) {
        posts.removeAll { $0.id == id }
        savePostsLocally()
        
        Task {
            do {
                try await firebaseService.deletePost(id: id)
            } catch {
                lastError = .firebaseError(error.localizedDescription)
                print("❌ Error deleting post: \(error)")
            }
        }
    }
    
    // MARK: - Maintenance Request Management
    func addMaintenanceRequest(_ request: MaintenanceRequest) {
        maintenanceRequests.insert(request, at: 0)
        saveMaintenanceRequestsLocally()
        
        Task {
            do {
                try await firebaseService.saveMaintenanceRequest(request)
                
                // Notify admins of new request
                if !isAdminLoggedIn {
                    notificationManager.sendMaintenanceRequestNotification()
                }
            } catch {
                lastError = .firebaseError(error.localizedDescription)
                print("❌ Error saving maintenance request: \(error)")
            }
        }
    }
    
    func updateMaintenanceRequest(_ request: MaintenanceRequest) {
        guard let index = maintenanceRequests.firstIndex(where: { $0.id == request.id }) else { return }
        
        maintenanceRequests[index] = request
        saveMaintenanceRequestsLocally()
        
        Task {
            do {
                try await firebaseService.updateMaintenanceRequest(request)
            } catch {
                lastError = .firebaseError(error.localizedDescription)
                print("❌ Error updating maintenance request: \(error)")
            }
        }
    }
    
    func deleteMaintenanceRequest(id: Int) {
        maintenanceRequests.removeAll { $0.id == id }
        saveMaintenanceRequestsLocally()
        
        Task {
            do {
                try await firebaseService.deleteMaintenanceRequest(id: id)
            } catch {
                lastError = .firebaseError(error.localizedDescription)
                print("❌ Error deleting maintenance request: \(error)")
            }
        }
    }
    
    // MARK: - Filtered Data Accessors
    var pendingRequests: [MaintenanceRequest] {
        maintenanceRequests.filter { $0.status == .pending }
    }
    
    var inProgressRequests: [MaintenanceRequest] {
        maintenanceRequests.filter { $0.status == .inProgress }
    }
    
    var completedRequests: [MaintenanceRequest] {
        maintenanceRequests.filter { $0.status == .completed }
    }
    
    var emergencyRequests: [MaintenanceRequest] {
        maintenanceRequests.filter { $0.priority == .emergency && $0.status != .completed }
    }
    
    func requestsByStatus(_ status: RequestStatus) -> [MaintenanceRequest] {
        maintenanceRequests.filter { $0.status == status }
    }
    
    func postsByCategory(_ category: PostCategory) -> [Post] {
        posts.filter { $0.category == category }
    }
    
    // MARK: - User Management
    func setCurrentUser(_ user: User) {
        currentUser = user
        saveCurrentUserLocally()
        
        // Save to Firebase
        Task {
            do {
                try await firebaseService.saveUser(user)
            } catch {
                print("❌ Error saving user: \(error)")
            }
        }
    }
    
    func clearCurrentUser() {
        currentUser = nil
        UserDefaults.standard.removeObject(forKey: StorageKeys.currentUser)
    }
    
    // MARK: - Local Storage
    private func loadFromLocalStorage() {
        // Load posts
        if let data = UserDefaults.standard.data(forKey: StorageKeys.posts),
           let decoded = try? JSONDecoder().decode([Post].self, from: data) {
            posts = decoded
        }
        
        // Load maintenance requests
        if let data = UserDefaults.standard.data(forKey: StorageKeys.maintenanceRequests),
           let decoded = try? JSONDecoder().decode([MaintenanceRequest].self, from: data) {
            maintenanceRequests = decoded
        }
        
        // Load current user
        if let data = UserDefaults.standard.data(forKey: StorageKeys.currentUser),
           let decoded = try? JSONDecoder().decode(User.self, from: data) {
            currentUser = decoded
        }
    }
    
    private func savePostsLocally() {
        if let encoded = try? JSONEncoder().encode(posts) {
            UserDefaults.standard.set(encoded, forKey: StorageKeys.posts)
        }
    }
    
    private func saveMaintenanceRequestsLocally() {
        if let encoded = try? JSONEncoder().encode(maintenanceRequests) {
            UserDefaults.standard.set(encoded, forKey: StorageKeys.maintenanceRequests)
        }
    }
    
    private func saveCurrentUserLocally() {
        if let user = currentUser,
           let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: StorageKeys.currentUser)
        }
    }
    
    // MARK: - Sample Data
    private func createSampleDataIfNeeded() {
        if posts.isEmpty {
            let samplePosts = [
                Post(
                    title: "Welcome to the Community Message Board!",
                    category: .announcement,
                    content: "This is your new community message board. Administrators can post announcements, updates, requests, and events here. Residents can submit maintenance requests through the maintenance page."
                ),
                Post(
                    title: "Pool Maintenance Schedule",
                    category: .update,
                    content: "The pool will be closed for maintenance every Tuesday from 6 AM to 10 AM. We apologize for any inconvenience."
                ),
                Post(
                    title: "Community BBQ Event",
                    category: .event,
                    content: "Join us for our annual community BBQ on Saturday, July 15th from 12 PM to 4 PM at the community center. Food and drinks will be provided!"
                )
            ]
            
            posts = samplePosts
            savePostsLocally()
            
            // Save to Firebase
            Task {
                for post in samplePosts {
                    try? await firebaseService.savePost(post)
                }
            }
        }
        
        if maintenanceRequests.isEmpty {
            var sampleRequests = [
                MaintenanceRequest(
                    name: "John Smith",
                    phone: "(555) 123-4567",
                    location: "101",
                    issueType: .plumbing,
                    priority: .high,
                    description: "Kitchen sink is leaking under the cabinet. Water is pooling on the floor.",
                    preferredTime: .morning
                ),
                MaintenanceRequest(
                    name: "Sarah Johnson",
                    phone: "(555) 987-6543",
                    location: "205",
                    issueType: .hvac,
                    priority: .medium,
                    description: "Air conditioning unit is not cooling properly. Making strange noises.",
                    preferredTime: .afternoon
                ),
                MaintenanceRequest(
                    name: "Mike Davis",
                    phone: "(555) 456-7890",
                    location: "312",
                    issueType: .electrical,
                    priority: .emergency,
                    description: "Power outlet in the living room is sparking. Need immediate attention.",
                    preferredTime: .anytime
                )
            ]
            
            // Set different statuses
            sampleRequests[1].status = .inProgress
            
            maintenanceRequests = sampleRequests
            saveMaintenanceRequestsLocally()
        }
    }
    
    // MARK: - Data Reset
    func clearAllData() {
        posts.removeAll()
        maintenanceRequests.removeAll()
        currentUser = nil
        appSettings = .default
        
        UserDefaults.standard.removeObject(forKey: StorageKeys.posts)
        UserDefaults.standard.removeObject(forKey: StorageKeys.maintenanceRequests)
        UserDefaults.standard.removeObject(forKey: StorageKeys.currentUser)
        UserDefaults.standard.removeObject(forKey: StorageKeys.appSettings)
    }
    
    // MARK: - App Settings Management
    func loadAppSettings() async -> AppSettings {
        do {
            if let data = try await firebaseService.getAppSettings() {
                let settings = AppSettings.fromFirestore(data)
                self.appSettings = settings
                saveAppSettingsLocally()
                return settings
            }
        } catch {
            print("⚠️ Failed to load app settings from Firebase: \(error.localizedDescription)")
        }
        
        // Try loading from local storage
        if let data = UserDefaults.standard.data(forKey: StorageKeys.appSettings),
           let settings = try? JSONDecoder().decode(AppSettings.self, from: data) {
            self.appSettings = settings
            return settings
        }
        
        return .default
    }
    
    func saveAppSettings(_ settings: AppSettings) async throws {
        try await firebaseService.saveAppSettings(settings.toFirestore())
        self.appSettings = settings
        saveAppSettingsLocally()
    }
    
    private func saveAppSettingsLocally() {
        if let data = try? JSONEncoder().encode(appSettings) {
            UserDefaults.standard.set(data, forKey: StorageKeys.appSettings)
        }
    }
    
    // MARK: - Admin Phone Management
    func loadAdminPhones() async -> [String] {
        do {
            return try await firebaseService.getAdminPhones()
        } catch {
            print("⚠️ Failed to load admin phones: \(error.localizedDescription)")
            return []
        }
    }
    
    func addAdminPhone(_ phone: String) async throws {
        try await firebaseService.addAdminPhone(phone)
    }
    
    func removeAdminPhone(_ phone: String) async throws {
        try await firebaseService.removeAdminPhone(phone)
    }
    
    // MARK: - Statistics
    var statistics: DashboardStatistics {
        DashboardStatistics(
            totalPosts: posts.count,
            totalRequests: maintenanceRequests.count,
            pendingCount: pendingRequests.count,
            inProgressCount: inProgressRequests.count,
            completedCount: completedRequests.count,
            emergencyCount: emergencyRequests.count
        )
    }
}

// MARK: - Dashboard Statistics
struct DashboardStatistics {
    let totalPosts: Int
    let totalRequests: Int
    let pendingCount: Int
    let inProgressCount: Int
    let completedCount: Int
    let emergencyCount: Int
    
    var completionRate: Double {
        guard totalRequests > 0 else { return 0 }
        return Double(completedCount) / Double(totalRequests) * 100
    }
}
