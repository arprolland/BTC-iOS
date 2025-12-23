//
//  BTCApp.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//  Optimized with cleaner initialization and better structure
//

import SwiftUI
import Firebase
import FirebaseAuth
import FirebaseMessaging
import UserNotifications

@main
struct BTCApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var dataManager = DataManager.shared
    @StateObject private var userAuth = UserAuthManager.shared
    @StateObject private var notificationManager = NotificationManager.shared
    
    init() {
        // Firebase is configured in AppDelegate (runs before this init)
        
        // Configure appearance
        configureAppearance()
    }
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(dataManager)
                .environmentObject(userAuth)
                .environmentObject(notificationManager)
        }
    }
    
    private func configureAppearance() {
        // Configure tab bar appearance
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithDefaultBackground()
        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
        
        // Configure navigation bar appearance
        let navBarAppearance = UINavigationBarAppearance()
        navBarAppearance.configureWithDefaultBackground()
        UINavigationBar.appearance().standardAppearance = navBarAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navBarAppearance
    }
}

// MARK: - Root View
struct RootView: View {
    @EnvironmentObject var userAuth: UserAuthManager
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var notificationManager: NotificationManager
    
    var body: some View {
        Group {
            if UserAuthManager.isTestMode {
                // Test mode: Skip authentication
                MainTabView()
                    .onAppear {
                        setupTestMode()
                    }
            } else {
                // Production mode: Require authentication
                switch userAuth.authState {
                case .unknown:
                    LoadingView()
                case .unauthenticated, .sendingCode, .awaitingCode, .verifyingCode:
                    SMSVerificationView()
                case .authenticated:
                    MainTabView()
                        .onAppear {
                            setupAuthenticatedUser()
                        }
                }
            }
        }
        .onAppear {
            setupNotifications()
        }
    }
    
    private func setupTestMode() {
        // Sign in as test user if not already authenticated
        if !userAuth.isAuthenticated {
            userAuth.signInAsTestUser(isAdmin: false) // Change to true to test admin features
        }
        
        if let user = userAuth.currentUser {
            dataManager.setCurrentUser(user)
        }
        
        // Setup Firebase listeners for test mode too
        dataManager.setupFirebaseListeners()
    }
    
    private func setupAuthenticatedUser() {
        if let user = userAuth.currentUser {
            dataManager.setCurrentUser(user)
            notificationManager.updateTopicSubscriptions(isAdmin: user.isAdmin)
            
            // Reconnect Firebase listeners now that user is authenticated
            dataManager.reconnectListeners()
        }
    }
    
    private func setupNotifications() {
        notificationManager.requestPermission()
        notificationManager.clearBadge()
    }
}

// MARK: - Loading View
struct LoadingView: View {
    var body: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Loading...")
                .font(AppTheme.Typography.subheadline)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - App Delegate
class AppDelegate: NSObject, UIApplicationDelegate {
    
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        // Configure Firebase FIRST - before any other Firebase services are accessed
        FirebaseApp.configure()
        
        // Set notification center delegate
        UNUserNotificationCenter.current().delegate = NotificationManager.shared
        
        return true
    }
    
    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        // Pass token to Firebase Auth
        Auth.auth().setAPNSToken(deviceToken, type: .unknown)
        
        // Pass token to Firebase Messaging
        Messaging.messaging().apnsToken = deviceToken
        
        // Notify that APNs token is ready
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            NotificationCenter.default.post(name: NSNotification.Name("APNsTokenReady"), object: nil)
        }
        
        print("✅ APNs token registered")
    }
    
    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        print("❌ Failed to register for remote notifications: \(error)")
    }
    
    func application(
        _ application: UIApplication,
        didReceiveRemoteNotification notification: [AnyHashable: Any],
        fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
    ) {
        // Handle Firebase Auth notification
        if Auth.auth().canHandleNotification(notification) {
            completionHandler(.noData)
            return
        }
        
        // Handle Firebase Messaging notification
        if notification["gcm.message_id"] != nil {
            Messaging.messaging().appDidReceiveMessage(notification)
        }
        
        completionHandler(.noData)
    }
    
    func application(
        _ application: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey: Any]
    ) -> Bool {
        // Handle Firebase Auth reCAPTCHA
        if Auth.auth().canHandle(url) {
            return true
        }
        return false
    }
}
