//
//  MainTabView.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var dataManager = DataManager.shared
    
    var body: some View {
        TabView {
            BulletinBoardView()
                .tabItem {
                    Image(systemName: "list.bullet.clipboard")
                    Text("Announcements")
                }
            
            MaintenanceView()
                .tabItem {
                    Image(systemName: "wrench.and.screwdriver")
                    Text("Maintenance")
                }
            
            AdminView()
                .tabItem {
                    Image(systemName: "person.badge.shield.checkmark")
                    Text("Admin")
                }
        }
        .accentColor(AppTheme.primaryPurple)
        .environmentObject(dataManager)
    }
}

struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
    }
}
