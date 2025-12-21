//
//  NotificationManager.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import Foundation
import UserNotifications
import Firebase
import FirebaseMessaging
import FirebaseAnalytics

class NotificationManager: NSObject, ObservableObject {
    static let shared = NotificationManager()
    
    // Track badge count manually since getBadgeCount doesn't exist
    private var currentBadgeCount = 0
    
    private override init() {
        super.init()
        setupFirebaseMessaging()
        
        // Listen for APNs token ready notification
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(apnsTokenReady),
            name: NSNotification.Name("APNsTokenReady"),
            object: nil
        )
    }
    
    @objc private func apnsTokenReady() {
        print("🔍 APNs token ready, retrying Firebase operations")
        
        // Wait a bit more to ensure APNs token is fully processed
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            // Retry FCM token and topic subscription
            Task {
                if let token = await self.getFCMToken() {
                    print("✅ FCM Token obtained: \(token)")
                }
                
                // Subscribe to appropriate topic based on user role
                if UserAuthManager.shared.isAdmin {
                    self.subscribeToTopic("admins")
                } else {
                    self.subscribeToTopic("users")
                }
            }
        }
    }
    
    // MARK: - Firebase Cloud Messaging Setup
    private func setupFirebaseMessaging() {
        Messaging.messaging().delegate = self
        UNUserNotificationCenter.current().delegate = self
    }
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }
    
    func sendNewPostNotification() {
        // Increment badge count
        currentBadgeCount += 1
        
        let content = UNMutableNotificationContent()
        content.title = "New Community Post"
        content.body = "New post from management! Read now!"
        content.sound = .default
        content.badge = NSNumber(value: currentBadgeCount)
        
        // Create trigger for immediate delivery
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        // Create request with unique identifier
        let request = UNNotificationRequest(
            identifier: "new_post_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        // Add notification request
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error sending new post notification: \(error)")
            } else {
                print("New post notification sent successfully with badge count: \(self.currentBadgeCount)")
            }
        }
    }
    
    // Test function for immediate notification (for testing purposes)
    func sendTestNotification() {
        // Increment badge count
        currentBadgeCount += 1
        
        let content = UNMutableNotificationContent()
        content.title = "Test Notification"
        content.body = "This is a test notification to verify the system works!"
        content.sound = .default
        content.badge = NSNumber(value: currentBadgeCount)
        
        // Create trigger for immediate delivery
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        // Create request with unique identifier
        let request = UNNotificationRequest(
            identifier: "test_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        // Add notification request
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error sending test notification: \(error)")
            } else {
                print("Test notification sent successfully with badge count: \(self.currentBadgeCount)")
            }
        }
    }
    
    func sendMaintenanceRequestNotification() {
        // Increment badge count
        currentBadgeCount += 1
        
        let content = UNMutableNotificationContent()
        content.title = "New Maintenance Request"
        content.body = "New maintenance request! Check now!"
        content.sound = .default
        content.badge = NSNumber(value: currentBadgeCount)
        
        // Create trigger for immediate delivery
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        // Create request with unique identifier
        let request = UNNotificationRequest(
            identifier: "maintenance_request_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        // Add notification request
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error sending maintenance request notification: \(error)")
            } else {
                print("Maintenance request notification sent successfully with badge count: \(self.currentBadgeCount)")
            }
        }
    }
    
    func clearBadge() {
        currentBadgeCount = 0
        UNUserNotificationCenter.current().setBadgeCount(0)
    }
    
    // Get current badge count for debugging
    func getCurrentBadgeCount(completion: @escaping (Int) -> Void) {
        completion(currentBadgeCount)
    }
    
    // Clear all pending notifications (useful for testing)
    func clearAllNotifications() {
        currentBadgeCount = 0
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        clearBadge()
    }
    
    // MARK: - Firebase Cloud Messaging
    func getFCMToken() async -> String? {
        do {
            let token = try await Messaging.messaging().token()
            return token
        } catch {
            print("Error getting FCM token: \(error)")
            return nil
        }
    }
    
    func subscribeToTopic(_ topic: String) {
        Messaging.messaging().subscribe(toTopic: topic) { error in
            if let error = error {
                print("Error subscribing to topic \(topic): \(error)")
            } else {
                print("Successfully subscribed to topic: \(topic)")
            }
        }
    }
    
    func unsubscribeFromTopic(_ topic: String) {
        Messaging.messaging().unsubscribe(fromTopic: topic) { error in
            if let error = error {
                print("Error unsubscribing from topic \(topic): \(error)")
            } else {
                print("Successfully unsubscribed from topic: \(topic)")
            }
        }
    }
}

// MARK: - MessagingDelegate
extension NotificationManager: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        print("Firebase registration token: \(String(describing: fcmToken))")
        
        // Store the token for server communication
        if let token = fcmToken {
            UserDefaults.standard.set(token, forKey: "fcmToken")
        }
    }
}

// MARK: - UNUserNotificationCenterDelegate
extension NotificationManager: UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Show notification even when app is in foreground
        if #available(iOS 14.0, *) {
            completionHandler([.banner, .sound, .badge])
        } else {
            completionHandler([.alert, .sound, .badge])
        }
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        // Handle notification tap
        let userInfo = response.notification.request.content.userInfo
        
        // Log analytics event
        Analytics.logEvent("notification_tapped", parameters: [
            "notification_type": userInfo["type"] as? String ?? "unknown"
        ])
        
        completionHandler()
    }
}
