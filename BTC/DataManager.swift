//
//  DataManager.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import Foundation
import SwiftUI

class DataManager: ObservableObject {
    static let shared = DataManager()
    
    @Published var posts: [Post] = []
    @Published var maintenanceRequests: [MaintenanceRequest] = []
    @Published var isAdminLoggedIn: Bool = false
    
    private let postsKey = "messageBoardPosts"
    private let maintenanceKey = "maintenanceRequests"
    private let adminKey = "adminLoggedIn"
    private let adminPassword = "admin123" // Change this in production
    
    private init() {
        loadData()
        createSampleDataIfNeeded()
    }
    
    // MARK: - Data Loading & Saving
    private func loadData() {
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
                )
            ]
            maintenanceRequests = sampleRequests
            saveMaintenanceRequests()
        }
    }
    
    // MARK: - Post Management
    func addPost(_ post: Post) {
        posts.insert(post, at: 0)
        savePosts()
    }
    
    func updatePost(_ post: Post) {
        if let index = posts.firstIndex(where: { $0.id == post.id }) {
            var updatedPost = post
            updatedPost.lastEdited = DateFormatter.postDateFormatter.string(from: Date())
            posts[index] = updatedPost
            savePosts()
        }
    }
    
    func deletePost(id: Int) {
        posts.removeAll { $0.id == id }
        savePosts()
    }
    
    // MARK: - Maintenance Request Management
    func addMaintenanceRequest(_ request: MaintenanceRequest) {
        maintenanceRequests.insert(request, at: 0)
        saveMaintenanceRequests()
    }
    
    func updateMaintenanceRequest(_ request: MaintenanceRequest) {
        if let index = maintenanceRequests.firstIndex(where: { $0.id == request.id }) {
            maintenanceRequests[index] = request
            saveMaintenanceRequests()
        }
    }
    
    func deleteMaintenanceRequest(id: Int) {
        maintenanceRequests.removeAll { $0.id == id }
        saveMaintenanceRequests()
    }
    
    // MARK: - Admin Management
    func loginAdmin(password: String) -> Bool {
        if password == adminPassword {
            isAdminLoggedIn = true
            saveAdminStatus()
            return true
        }
        return false
    }
    
    func logoutAdmin() {
        isAdminLoggedIn = false
        saveAdminStatus()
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

