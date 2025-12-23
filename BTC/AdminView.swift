//
//  AdminView.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//  Optimized with cleaner admin dashboard and better organization
//

import SwiftUI

struct AdminView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var userAuth: UserAuthManager
    @State private var showingSignOutAlert = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                PageHeader(
                    title: userAuth.isAdmin ? "Admin Panel" : "Contact Management",
                    subtitle: userAuth.isAdmin
                        ? "Manage announcements and community posts"
                        : "Get help and contact management",
                    icon: userAuth.isAdmin ? "person.badge.shield.checkmark" : "person.circle"
                )
                
                if userAuth.isAdmin {
                    AdminDashboardView(showingSignOutAlert: $showingSignOutAlert)
                } else {
                    ContactManagementView(showingSignOutAlert: $showingSignOutAlert)
                }
            }
            .navigationBarHidden(true)
            .alert("Sign Out", isPresented: $showingSignOutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    userAuth.signOut()
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
        }
    }
}

// MARK: - Admin Dashboard View
struct AdminDashboardView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var userAuth: UserAuthManager
    @Binding var showingSignOutAlert: Bool
    @State private var showingAddPost = false
    @State private var showingManagePosts = false
    @State private var showingMaintenanceRequests = false
    @State private var showingSettings = false
    
    private var stats: DashboardStatistics {
        dataManager.statistics
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppTheme.Spacing.lg) {
                // Welcome Section
                WelcomeCard(user: userAuth.currentUser)
                
                // Quick Stats
                QuickStatsGrid(stats: stats)
                
                // Quick Actions
                QuickActionsSection(
                    showingAddPost: $showingAddPost,
                    showingManagePosts: $showingManagePosts,
                    showingMaintenanceRequests: $showingMaintenanceRequests,
                    showingSettings: $showingSettings
                )
                
                // Recent Activity
                RecentActivitySection()
                
                // Sign Out Button
                SignOutButton(showingAlert: $showingSignOutAlert)
                    .padding(.top, AppTheme.Spacing.md)
            }
            .padding()
        }
        .sheet(isPresented: $showingAddPost) {
            AddPostView()
        }
        .sheet(isPresented: $showingManagePosts) {
            ManagePostsView()
        }
        .sheet(isPresented: $showingMaintenanceRequests) {
            MaintenanceRequestsView()
        }
        .sheet(isPresented: $showingSettings) {
            AdminSettingsView()
        }
    }
}

// MARK: - Welcome Card
struct WelcomeCard: View {
    let user: User?
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text("Welcome, Administrator")
                .font(.title2)
                .fontWeight(.bold)
            
            if let user = user {
                Text("Logged in as: \(user.displayName)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Text("Manage your community message board")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(AppTheme.gradientPurple)
        .foregroundColor(.white)
        .cornerRadius(AppTheme.Radius.md)
    }
}

// MARK: - Quick Stats Grid
struct QuickStatsGrid: View {
    let stats: DashboardStatistics
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text("Quick Stats")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: AppTheme.Spacing.sm) {
                StatCard(
                    title: "Pending",
                    value: "\(stats.pendingCount)",
                    icon: "clock.fill",
                    color: AppTheme.pendingYellow
                )
                
                StatCard(
                    title: "In Progress",
                    value: "\(stats.inProgressCount)",
                    icon: "wrench.fill",
                    color: AppTheme.inProgressBlue
                )
                
                StatCard(
                    title: "Completed",
                    value: "\(stats.completedCount)",
                    icon: "checkmark.circle.fill",
                    color: AppTheme.completedGreen
                )
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.xs) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(AppTheme.Radius.sm)
    }
}

// MARK: - Quick Actions Section
struct QuickActionsSection: View {
    @Binding var showingAddPost: Bool
    @Binding var showingManagePosts: Bool
    @Binding var showingMaintenanceRequests: Bool
    @Binding var showingSettings: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text("Quick Actions")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: AppTheme.Spacing.sm) {
                ActionButton(
                    title: "Add New Post",
                    subtitle: "Create a new community announcement",
                    icon: "plus.circle.fill",
                    color: AppTheme.primaryPurple
                ) {
                    showingAddPost = true
                }
                
                ActionButton(
                    title: "Manage Posts",
                    subtitle: "Edit or delete existing posts",
                    icon: "list.bullet.rectangle",
                    color: AppTheme.updateBlue
                ) {
                    showingManagePosts = true
                }
                
                ActionButton(
                    title: "Maintenance Requests",
                    subtitle: "View and manage maintenance requests",
                    icon: "wrench.and.screwdriver.fill",
                    color: AppTheme.highPriorityOrange
                ) {
                    showingMaintenanceRequests = true
                }
                
                ActionButton(
                    title: "Settings",
                    subtitle: "Manage contact info and admin access",
                    icon: "gearshape.fill",
                    color: .gray
                ) {
                    showingSettings = true
                }
            }
        }
    }
}

struct ActionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .frame(width: 40)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(AppTheme.Radius.md)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.md)
                    .stroke(Color(.systemGray4), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Recent Activity Section
struct RecentActivitySection: View {
    @EnvironmentObject var dataManager: DataManager
    
    private var recentRequests: [MaintenanceRequest] {
        Array(dataManager.maintenanceRequests.prefix(3))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text("Recent Requests")
                .font(.headline)
                .fontWeight(.semibold)
            
            if recentRequests.isEmpty {
                Text("No recent requests")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(recentRequests) { request in
                    RecentRequestCard(request: request)
                }
            }
        }
    }
}

struct RecentRequestCard: View {
    let request: MaintenanceRequest
    
    var body: some View {
        HStack {
            Circle()
                .fill(request.status.color)
                .frame(width: 10, height: 10)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(request.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("Unit \(request.location) • \(request.issueType.displayName)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(request.status.displayName)
                .appBadge(color: request.status.color, size: .small)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(AppTheme.Radius.sm)
    }
}

// MARK: - Contact Management View (for non-admins)
struct ContactManagementView: View {
    @EnvironmentObject var userAuth: UserAuthManager
    @EnvironmentObject var dataManager: DataManager
    @Binding var showingSignOutAlert: Bool
    
    private var formattedPhone: String {
        let phone = dataManager.appSettings.contactPhone
        let digits = phone.filter { $0.isNumber }
        
        // Format as +1 (XXX) XXX-XXXX
        if digits.count == 11, digits.hasPrefix("1") {
            let areaCode = digits.dropFirst().prefix(3)
            let prefix = digits.dropFirst(4).prefix(3)
            let line = digits.suffix(4)
            return "+1 (\(areaCode)) \(prefix)-\(line)"
        } else if digits.count == 10 {
            let areaCode = digits.prefix(3)
            let prefix = digits.dropFirst(3).prefix(3)
            let line = digits.suffix(4)
            return "+1 (\(areaCode)) \(prefix)-\(line)"
        }
        return phone
    }
    
    private var dialablePhone: String {
        let digits = dataManager.appSettings.contactPhone.filter { $0.isNumber }
        if digits.count == 10 {
            return "+1\(digits)"
        } else if digits.count == 11, digits.hasPrefix("1") {
            return "+\(digits)"
        }
        return dataManager.appSettings.contactPhone
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppTheme.Spacing.xl) {
                // Welcome Section
                VStack(spacing: AppTheme.Spacing.md) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(AppTheme.primaryPurple)
                    
                    Text("Welcome!")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    if let user = userAuth.currentUser {
                        Text("Hello, \(user.displayName)")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    
                    Text("Need help or have questions? Contact management directly.")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                
                // Contact Options
                VStack(spacing: AppTheme.Spacing.md) {
                    ContactButton(
                        icon: "phone.fill",
                        title: "Call Management",
                        subtitle: formattedPhone,
                        isPrimary: true
                    ) {
                        if let url = URL(string: "tel:\(dialablePhone)") {
                            UIApplication.shared.open(url)
                        }
                    }
                    
                    ContactButton(
                        icon: "envelope.fill",
                        title: "Email Management",
                        subtitle: dataManager.appSettings.contactEmail,
                        isPrimary: false
                    ) {
                        if let url = URL(string: "mailto:\(dataManager.appSettings.contactEmail)") {
                            UIApplication.shared.open(url)
                        }
                    }
                }
                
                // Help Information
                HelpSection()
                
                // Sign Out Button
                SignOutButton(showingAlert: $showingSignOutAlert)
                    .padding(.top, AppTheme.Spacing.md)
            }
            .padding()
        }
        .task {
            // Load settings when view appears
            _ = await dataManager.loadAppSettings()
        }
    }
}

struct ContactButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let isPrimary: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                
                VStack(alignment: .leading) {
                    Text(title)
                        .font(.headline)
                    Text(subtitle)
                        .font(.subheadline)
                        .opacity(0.8)
                }
                
                Spacer()
                
                Image(systemName: "arrow.right.circle.fill")
                    .font(.title2)
            }
            .foregroundColor(isPrimary ? .white : AppTheme.primaryPurple)
            .padding()
            .background(isPrimary ? AppTheme.primaryPurple : Color.clear)
            .cornerRadius(AppTheme.Radius.md)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.md)
                    .stroke(AppTheme.primaryPurple, lineWidth: isPrimary ? 0 : 1)
            )
        }
    }
}

struct HelpSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text("Common Issues")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                HelpItem(text: "Maintenance requests")
                HelpItem(text: "Community announcements")
                HelpItem(text: "Account questions")
                HelpItem(text: "General inquiries")
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(AppTheme.Radius.md)
    }
}

struct HelpItem: View {
    let text: String
    
    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(AppTheme.primaryPurple)
                .font(.caption)
            Text(text)
                .font(.subheadline)
            Spacer()
        }
    }
}

// MARK: - Sign Out Button
struct SignOutButton: View {
    @Binding var showingAlert: Bool
    
    var body: some View {
        Button(action: { showingAlert = true }) {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                Text("Sign Out")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.red)
            .foregroundColor(.white)
            .cornerRadius(AppTheme.Radius.md)
        }
    }
}

// MARK: - Preview
struct AdminView_Previews: PreviewProvider {
    static var previews: some View {
        AdminView()
            .environmentObject(DataManager.shared)
            .environmentObject(UserAuthManager.shared)
    }
}
