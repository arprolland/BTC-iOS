//
//  MainTabView.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//  Optimized with cleaner navigation structure
//

import SwiftUI

// MARK: - Tab Items
enum TabItem: Int, CaseIterable {
    case announcements
    case maintenance
    case admin
    
    var title: String {
        switch self {
        case .announcements: return "Announcements"
        case .maintenance: return "Maintenance"
        case .admin: return "Admin"
        }
    }
    
    var icon: String {
        switch self {
        case .announcements: return "list.bullet.clipboard"
        case .maintenance: return "wrench.and.screwdriver"
        case .admin: return "person.badge.shield.checkmark"
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var userAuth: UserAuthManager
    @State private var selectedTab: TabItem = .announcements
    
    var body: some View {
        TabView(selection: $selectedTab) {
            BulletinBoardView()
                .tabItem {
                    Label(TabItem.announcements.title, systemImage: TabItem.announcements.icon)
                }
                .tag(TabItem.announcements)
            
            MaintenanceView()
                .tabItem {
                    Label(TabItem.maintenance.title, systemImage: TabItem.maintenance.icon)
                }
                .tag(TabItem.maintenance)
            
            AdminView()
                .tabItem {
                    Label(TabItem.admin.title, systemImage: TabItem.admin.icon)
                }
                .tag(TabItem.admin)
        }
        .accentColor(AppTheme.primaryPurple)
        .onReceive(NotificationCenter.default.publisher(for: .navigateToBulletinBoard)) { _ in
            selectedTab = .announcements
        }
        .onReceive(NotificationCenter.default.publisher(for: .navigateToMaintenance)) { _ in
            selectedTab = .maintenance
        }
        .onReceive(NotificationCenter.default.publisher(for: .navigateToMaintenanceRequests)) { _ in
            if userAuth.isAdmin {
                selectedTab = .admin
            }
        }
    }
}

// MARK: - Content View (Wrapper)
struct ContentView: View {
    var body: some View {
        MainTabView()
    }
}

// MARK: - Previews
struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
            .environmentObject(DataManager.shared)
            .environmentObject(UserAuthManager.shared)
    }
}