//
//  NotificationManager.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//  Optimized with cleaner notification handling
//

import Foundation
import UserNotifications
import Firebase
import FirebaseMessaging
import FirebaseAnalytics
import UIKit

// MARK: - Notification Types
enum NotificationType: String {
    case newPost = "new_post"
    case maintenanceRequest = "maintenance_request"
    case statusUpdate = "status_update"
    case test = "test"
    
    var title: String {
        switch self {
        case .newPost: return "New Community Post"
        case .maintenanceRequest: return "New Maintenance Request"
        case .statusUpdate: return "Request Status Updated"
        case .test: return "Test Notification"
        }
    }
    
    var defaultBody: String {
        switch self {
        case .newPost: return "A new post has been added to the message board"
        case .maintenanceRequest: return "A new maintenance request has been submitted"
        case .statusUpdate: return "Your maintenance request status has been updated"
        case .test: return "This is a test notification"
        }
    }
}

// MARK: - Notification Manager
@MainActor
class NotificationManager: NSObject, ObservableObject {
    static let shared = NotificationManager()
    
    // MARK: - Published Properties
    @Published private(set) var isPermissionGranted = false
    @Published private(set) var fcmToken: String?
    @Published private(set) var badgeCount = 0
    
    // MARK: - Private Properties
    private let notificationCenter = UNUserNotificationCenter.current()
    
    // MARK: - Initialization
    override private init() {
        super.init()
        setupNotifications()
        checkPermissionStatus()
    }
    
    private func setupNotifications() {
        notificationCenter.delegate = self
        Messaging.messaging().delegate = self
        
        // Listen for APNs token ready notification
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAPNsTokenReady),
            name: NSNotification.Name("APNsTokenReady"),
            object: nil
        )
    }
    
    @objc private func handleAPNsTokenReady() {
        Task {
            await refreshFCMToken()
            await subscribeToDefaultTopics()
        }
    }
    
    // MARK: - Permission Management
    func requestPermission() {
        notificationCenter.requestAuthorization(options: [.alert, .sound, .badge]) { [weak self] granted, error in
            Task { @MainActor in
                self?.isPermissionGranted = granted
                
                if granted {
                    UIApplication.shared.registerForRemoteNotifications()
                }
                
                if let error = error {
                    print("❌ Notification permission error: \(error)")
                }
            }
        }
    }
    
    private func checkPermissionStatus() {
        notificationCenter.getNotificationSettings { [weak self] settings in
            Task { @MainActor in
                self?.isPermissionGranted = settings.authorizationStatus == .authorized
            }
        }
    }
    
    // MARK: - Local Notifications
    func sendLocalNotification(
        type: NotificationType,
        body: String? = nil,
        delay: TimeInterval = 1
    ) {
        let content = UNMutableNotificationContent()
        content.title = type.title
        content.body = body ?? type.defaultBody
        content.sound = .default
        
        badgeCount += 1
        content.badge = NSNumber(value: badgeCount)
        
        content.userInfo = [
            "type": type.rawValue,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
        let request = UNNotificationRequest(
            identifier: "\(type.rawValue)_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        notificationCenter.add(request) { error in
            if let error = error {
                print("❌ Error sending notification: \(error)")
            }
        }
    }
    
    func sendNewPostNotification(postTitle: String? = nil) {
        let body = postTitle != nil ? "New post: \(postTitle!)" : NotificationType.newPost.defaultBody
        sendLocalNotification(type: .newPost, body: body)
    }
    
    func sendMaintenanceRequestNotification(location: String? = nil) {
        let body = location != nil 
            ? "New maintenance request from Unit \(location!)" 
            : NotificationType.maintenanceRequest.defaultBody
        sendLocalNotification(type: .maintenanceRequest, body: body)
    }
    
    func sendStatusUpdateNotification(status: String) {
        sendLocalNotification(type: .statusUpdate, body: "Your request is now: \(status)")
    }
    
    func sendTestNotification() {
        sendLocalNotification(type: .test)
    }
    
    // MARK: - Badge Management
    func clearBadge() {
        badgeCount = 0
        notificationCenter.setBadgeCount(0)
    }
    
    func decrementBadge() {
        if badgeCount > 0 {
            badgeCount -= 1
            notificationCenter.setBadgeCount(badgeCount)
        }
    }
    
    // MARK: - Clear Notifications
    func clearAllNotifications() {
        notificationCenter.removeAllPendingNotificationRequests()
        notificationCenter.removeAllDeliveredNotifications()
        clearBadge()
    }
    
    // MARK: - FCM Token Management
    func refreshFCMToken() async {
        do {
            let token = try await Messaging.messaging().token()
            fcmToken = token
            UserDefaults.standard.set(token, forKey: "fcmToken")
            print("✅ FCM Token: \(token)")
        } catch {
            print("❌ Error getting FCM token: \(error)")
        }
    }
    
    // MARK: - Topic Subscription
    func subscribeToTopic(_ topic: String) {
        Messaging.messaging().subscribe(toTopic: topic) { error in
            if let error = error {
                print("❌ Error subscribing to \(topic): \(error)")
            } else {
                print("✅ Subscribed to topic: \(topic)")
            }
        }
    }
    
    func unsubscribeFromTopic(_ topic: String) {
        Messaging.messaging().unsubscribe(fromTopic: topic) { error in
            if let error = error {
                print("❌ Error unsubscribing from \(topic): \(error)")
            } else {
                print("✅ Unsubscribed from topic: \(topic)")
            }
        }
    }
    
    private func subscribeToDefaultTopics() async {
        // Subscribe to general topic
        subscribeToTopic("all_users")
        
        // Subscribe to role-specific topic
        if UserAuthManager.shared.isAdmin {
            subscribeToTopic("admins")
            unsubscribeFromTopic("residents")
        } else {
            subscribeToTopic("residents")
            unsubscribeFromTopic("admins")
        }
    }
    
    func updateTopicSubscriptions(isAdmin: Bool) {
        if isAdmin {
            subscribeToTopic("admins")
            unsubscribeFromTopic("residents")
        } else {
            subscribeToTopic("residents")
            unsubscribeFromTopic("admins")
        }
    }
}

// MARK: - UNUserNotificationCenterDelegate
extension NotificationManager: UNUserNotificationCenterDelegate {
    
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Show notification even when app is in foreground
        completionHandler([.banner, .sound, .badge])
    }
    
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        
        // Log analytics event
        if let type = userInfo["type"] as? String {
            Analytics.logEvent("notification_tapped", parameters: [
                "notification_type": type
            ])
        }
        
        // Handle different notification types
        if let typeString = userInfo["type"] as? String,
           let type = NotificationType(rawValue: typeString) {
            Task { @MainActor in
                handleNotificationTap(type: type, userInfo: userInfo)
            }
        }
        
        completionHandler()
    }
    
    @MainActor
    private func handleNotificationTap(type: NotificationType, userInfo: [AnyHashable: Any]) {
        // Handle navigation based on notification type
        switch type {
        case .newPost:
            // Navigate to bulletin board
            NotificationCenter.default.post(name: .navigateToBulletinBoard, object: nil)
        case .maintenanceRequest:
            // Navigate to maintenance requests (admin)
            NotificationCenter.default.post(name: .navigateToMaintenanceRequests, object: nil)
        case .statusUpdate:
            // Navigate to maintenance view
            NotificationCenter.default.post(name: .navigateToMaintenance, object: nil)
        case .test:
            break
        }
    }
}

// MARK: - MessagingDelegate
extension NotificationManager: MessagingDelegate {
    
    nonisolated func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let token = fcmToken else { return }
        
        Task { @MainActor in
            self.fcmToken = token
            UserDefaults.standard.set(token, forKey: "fcmToken")
            print("✅ FCM Token refreshed: \(token)")
            
            // Save token to Firebase for the current user
            if let userId = UserAuthManager.shared.currentUser?.id.uuidString {
                try? await FirebaseService.shared.saveFCMToken(token, userId: userId)
            }
        }
    }
}

// MARK: - Navigation Notifications
extension Notification.Name {
    static let navigateToBulletinBoard = Notification.Name("navigateToBulletinBoard")
    static let navigateToMaintenanceRequests = Notification.Name("navigateToMaintenanceRequests")
    static let navigateToMaintenance = Notification.Name("navigateToMaintenance")
}