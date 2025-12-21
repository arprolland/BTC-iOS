//
//  BTCApp.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import SwiftUI
import Firebase
import FirebaseAuth
import FirebaseMessaging
import UserNotifications

@main
struct BTCApp: App {
    @StateObject private var dataManager = DataManager.shared
    @StateObject private var userAuth = UserAuthManager.shared
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    init() {
        // Initialize Firebase
        FirebaseApp.configure()
    }
    
    private func setupFirebaseMessaging() {
        // FCM token and topic subscription will happen automatically when APNs token is ready
        print("🔍 Firebase Messaging setup complete - waiting for APNs token")
    }
    
    private func requestAPNsToken() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("✅ Notification permission granted")
                DispatchQueue.main.async {
                    // Register for remote notifications
                    UIApplication.shared.registerForRemoteNotifications()
                    print("✅ Registered for remote notifications")
                }
            } else {
                print("❌ Notification permission denied: \(error?.localizedDescription ?? "Unknown error")")
            }
        }
    }
    
    var body: some Scene {
        WindowGroup {
            // For v1: Skip phone verification and go directly to ContentView
            ContentView()
                .environmentObject(dataManager)
                .environmentObject(userAuth)
                .onAppear {
                    // Sync user data with DataManager
                    if let user = userAuth.currentUser {
                        dataManager.setCurrentUser(user)
                    }
                    
                    // Request notification permissions on app launch
                    NotificationManager.shared.requestPermission()
                    // Clear notification badge when app opens
                    NotificationManager.shared.clearBadge()
                    // Get FCM token and subscribe to topics
                    setupFirebaseMessaging()
                    
                    // Note: APNs token request removed since we're not using phone auth for v1
                    // requestAPNsToken()
                }
            
            // Phone verification removed for v1 testing
            // Original code:
            // Group {
            //     if userAuth.hasCompletedVerification {
            //         ContentView()
            //             .environmentObject(dataManager)
            //             .environmentObject(userAuth)
            //             .onAppear {
            //                 if let user = userAuth.currentUser {
            //                     dataManager.setCurrentUser(user)
            //                 }
            //             }
            //     } else {
            //         SMSVerificationView()
            //             .environmentObject(userAuth)
            //     }
            // }
        }
    }
}

// MARK: - AppDelegate for Firebase Phone Auth
class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        print("✅ AppDelegate didFinishLaunchingWithOptions")
        
        // Set notification center delegate as per Firebase docs
        if #available(iOS 10.0, *) {
            UNUserNotificationCenter.current().delegate = self
        }
        
        return true
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        print("✅ APNs token registered: \(deviceToken)")
        
        // Add safety checks before setting tokens
        guard !deviceToken.isEmpty else {
            print("❌ APNs token is empty")
            return
        }
        
        // Pass device token to Firebase Auth
        Auth.auth().setAPNSToken(deviceToken, type: .unknown)
        print("✅ APNs token set in Firebase Auth")
        
        // Pass device token to Firebase Messaging
        Messaging.messaging().apnsToken = deviceToken
        print("✅ APNs token set in Firebase Messaging")
        
        // Notify that APNs token is ready
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            print("🔍 APNs token fully processed, Firebase should be ready")
            NotificationCenter.default.post(name: NSNotification.Name("APNsTokenReady"), object: nil)
        }
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("❌ Failed to register for remote notifications: \(error.localizedDescription)")
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification notification: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        print("🔍 AppDelegate received remote notification: \(notification)")
        
        // Handle the message for firebase auth phone verification
        if Auth.auth().canHandleNotification(notification) {
            print("✅ Firebase Auth handled the notification")
            completionHandler(.noData)
            return
        }
        
        // Handle it for firebase messaging analytics
        if ((notification["gcm.message_id"]) != nil) {
            Messaging.messaging().appDidReceiveMessage(notification)
        }
        
        print("ℹ️ Notification not handled by Firebase Auth")
        completionHandler(.noData)
    }
    
    func application(_ application: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any]) -> Bool {
        print("🔍 AppDelegate received URL: \(url)")
        
        // Handle auth reCAPTCHA when silent push notifications aren't available
        if Auth.auth().canHandle(url) {
            print("✅ Firebase Auth handled the URL")
            return true
        }
        
        print("ℹ️ URL not handled by Firebase Auth")
        return false
    }
}
