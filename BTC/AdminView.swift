//
//  AdminView.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import SwiftUI

struct AdminView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var userAuth: UserAuthManager
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: userAuth.isAdmin ? "person.badge.shield.checkmark" : "person.circle")
                            .font(.title2)
                            .foregroundColor(AppTheme.primaryPurple)
                        Text(userAuth.isAdmin ? "Admin Panel" : "Contact Management")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                    }
                    
                    Text(userAuth.isAdmin ? 
                         "Manage announcements and community posts" : 
                         "Get help and contact management")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.systemBackground))
                
                // Content
                if userAuth.isAdmin {
                    AdminDashboardView()
                } else {
                    ContactManagementView()
                }
            }
            .navigationBarHidden(true)
        }
    }
}

struct ContactManagementView: View {
    @EnvironmentObject var userAuth: UserAuthManager
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                Spacer()
                
                // Welcome Section
                VStack(spacing: 16) {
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
                        .padding(.horizontal)
                }
                
                // Contact Options
                VStack(spacing: 16) {
                    // Primary Contact Button
                    Button(action: {
                        if let url = URL(string: "tel:+1234567890") {
                            UIApplication.shared.open(url)
                        }
                    }) {
                        HStack {
                            Image(systemName: "phone.fill")
                                .font(.title2)
                            VStack(alignment: .leading) {
                                Text("Call Management")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                Text("+1 (234) 567-8900")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.title2)
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(AppTheme.primaryPurple)
                        .cornerRadius(16)
                    }
                    
                    // Secondary Contact Options
                    VStack(spacing: 12) {
                        ContactOptionButton(
                            icon: "envelope.fill",
                            title: "Email Management",
                            subtitle: "management@varsitytownhomes.com",
                            action: {
                                if let url = URL(string: "mailto:management@varsitytownhomes.com") {
                                    UIApplication.shared.open(url)
                                }
                            }
                        )
                        
                    }
                }
                .padding(.horizontal)
                
                // Help Information
                VStack(spacing: 12) {
                    Text("Common Issues")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    VStack(spacing: 8) {
                        HelpItem(text: "Maintenance requests")
                        HelpItem(text: "Community announcements")
                        HelpItem(text: "Account questions")
                        HelpItem(text: "General inquiries")
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)
                
                Spacer()
            }
            .padding()
        }
    }
}

struct ContactOptionButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(AppTheme.primaryPurple)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "arrow.right")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(.systemGray4), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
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
                .foregroundColor(.primary)
            Spacer()
        }
    }
}

struct AdminDashboardView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var userAuth: UserAuthManager
    @State private var showingAddPost = false
    @State private var showingManagePosts = false
    @State private var showingMaintenanceRequests = false
    @State private var currentBadgeCount = 0
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Welcome Header
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Welcome, Administrator")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            if let user = userAuth.currentUser {
                                Text("Logged in as: \(user.displayName)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Text("Manage your community message board")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Button(action: logout) {
                            HStack {
                                Image(systemName: "arrow.right.square")
                                Text("Logout")
                            }
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.red)
                            .cornerRadius(8)
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                
                // Action Buttons
                VStack(spacing: 12) {
                    AdminActionButton(
                        title: "Add New Post",
                        icon: "plus.circle.fill",
                        color: AppTheme.primaryPurple
                    ) {
                        showingAddPost = true
                    }
                    
                    AdminActionButton(
                        title: "Manage Posts",
                        icon: "pencil.circle.fill",
                        color: AppTheme.updateBlue
                    ) {
                        showingManagePosts = true
                    }
                    
                    AdminActionButton(
                        title: "View Maintenance Requests",
                        icon: "wrench.and.screwdriver.fill",
                        color: AppTheme.requestYellow
                    ) {
                        showingMaintenanceRequests = true
                    }
                }
                
                // Quick Stats
                AdminStatsView()
                
                // Test Notifications Section (for development/testing)
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Test Notifications")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        if currentBadgeCount > 0 {
                            Text("Badge: \(currentBadgeCount)")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(AppTheme.primaryPurple)
                                .cornerRadius(12)
                        }
                    }
                    
                    VStack(spacing: 8) {
                        Button(action: {
                            NotificationManager.shared.sendTestNotification()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                updateBadgeCount()
                            }
                        }) {
                            HStack {
                                Image(systemName: "bell.fill")
                                Text("Send Test Notification")
                            }
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(AppTheme.primaryPurple)
                            .cornerRadius(8)
                        }
                        
                        Button(action: {
                            NotificationManager.shared.sendNewPostNotification()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                updateBadgeCount()
                            }
                        }) {
                            HStack {
                                Image(systemName: "megaphone.fill")
                                Text("Test Post Notification")
                            }
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(AppTheme.announcementGreen)
                            .cornerRadius(8)
                        }
                        
                        Button(action: {
                            NotificationManager.shared.sendMaintenanceRequestNotification()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                updateBadgeCount()
                            }
                        }) {
                            HStack {
                                Image(systemName: "wrench.fill")
                                Text("Test Maintenance Notification")
                            }
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(AppTheme.requestYellow)
                            .cornerRadius(8)
                        }
                        
                        Button(action: {
                            NotificationManager.shared.clearAllNotifications()
                            updateBadgeCount()
                        }) {
                            HStack {
                                Image(systemName: "trash.fill")
                                Text("Clear All Notifications")
                            }
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color.red)
                            .cornerRadius(8)
                        }
                    }
                    
                    Text("Use these buttons to test notifications. Notifications will stack with increasing badge counts. Make sure to minimize the app or lock your device to see them.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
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
        .onAppear {
            updateBadgeCount()
        }
    }
    
    private func logout() {
        dataManager.logoutAdmin()
        userAuth.logout()
    }
    
    private func updateBadgeCount() {
        NotificationManager.shared.getCurrentBadgeCount { count in
            DispatchQueue.main.async {
                self.currentBadgeCount = count
            }
        }
    }
}

struct AdminActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.subheadline)
            }
            .foregroundColor(.white)
            .padding()
            .background(color)
            .cornerRadius(12)
        }
    }
}

struct AdminStatsView: View {
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Stats")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 16) {
                StatCard(
                    title: "Total Posts",
                    value: "\(dataManager.posts.count)",
                    icon: "list.bullet.rectangle",
                    color: AppTheme.updateBlue
                )
                
                StatCard(
                    title: "Maintenance Requests",
                    value: "\(dataManager.maintenanceRequests.count)",
                    icon: "wrench.and.screwdriver",
                    color: AppTheme.requestYellow
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

struct AddPostView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var selectedCategory: PostCategory = .announcement
    @State private var content = ""
    @State private var isSubmitting = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Post Details") {
                    TextField("Title", text: $title)
                    
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(PostCategory.allCases, id: \.self) { category in
                            Text(category.displayName).tag(category)
                        }
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Content")
                            .font(.headline)
                        TextEditor(text: $content)
                            .frame(minHeight: 150)
                    }
                }
            }
            .navigationTitle("Add New Post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Post") {
                        submitPost()
                    }
                    .disabled(title.isEmpty || content.isEmpty || isSubmitting)
                }
            }
        }
    }
    
    private func submitPost() {
        isSubmitting = true
        
        let post = Post(
            title: title,
            category: selectedCategory,
            content: content
        )
        
        dataManager.addPost(post)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            dismiss()
        }
    }
}

struct ManagePostsView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(dataManager.posts) { post in
                    AdminPostRowView(post: post)
                }
                .onDelete(perform: deletePosts)
            }
            .navigationTitle("Manage Posts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func deletePosts(offsets: IndexSet) {
        for index in offsets {
            let post = dataManager.posts[index]
            dataManager.deletePost(id: post.id)
        }
    }
}

struct AdminPostRowView: View {
    let post: Post
    @EnvironmentObject var dataManager: DataManager
    @State private var showingEditSheet = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(post.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                CategoryBadge(category: post.category)
            }
            
            Text(post.content)
                .font(.body)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack {
                Text(post.date)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Button("Edit") {
                    showingEditSheet = true
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
        }
        .padding(.vertical, 4)
        .sheet(isPresented: $showingEditSheet) {
            EditPostView(post: post)
        }
    }
}

struct EditPostView: View {
    let post: Post
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var title: String
    @State private var selectedCategory: PostCategory
    @State private var content: String
    @State private var isSubmitting = false
    
    init(post: Post) {
        self.post = post
        self._title = State(initialValue: post.title)
        self._selectedCategory = State(initialValue: post.category)
        self._content = State(initialValue: post.content)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Post Details") {
                    TextField("Title", text: $title)
                    
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(PostCategory.allCases, id: \.self) { category in
                            Text(category.displayName).tag(category)
                        }
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Content")
                            .font(.headline)
                        TextEditor(text: $content)
                            .frame(minHeight: 150)
                    }
                }
            }
            .navigationTitle("Edit Post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Update") {
                        updatePost()
                    }
                    .disabled(title.isEmpty || content.isEmpty || isSubmitting)
                }
            }
        }
    }
    
    private func updatePost() {
        isSubmitting = true
        
        var updatedPost = post
        updatedPost.title = title
        updatedPost.category = selectedCategory
        updatedPost.content = content
        
        dataManager.updatePost(updatedPost)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            dismiss()
        }
    }
}

struct AdminView_Previews: PreviewProvider {
    static var previews: some View {
        AdminView()
            .environmentObject(DataManager.shared)
    }
}
