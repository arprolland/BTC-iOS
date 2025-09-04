//
//  AdminView.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import SwiftUI

struct AdminView: View {
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "person.badge.shield.checkmark")
                            .font(.title2)
                            .foregroundColor(AppTheme.primaryPurple)
                        Text("Admin Panel")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                    }
                    
                    Text("Manage announcements and community posts")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.systemBackground))
                
                // Content
                if dataManager.isAdminLoggedIn {
                    AdminDashboardView()
                } else {
                    AdminLoginView()
                }
            }
            .navigationBarHidden(true)
        }
    }
}

struct AdminLoginView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var password = ""
    @State private var showingErrorAlert = false
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            VStack(spacing: 16) {
                Image(systemName: "lock.shield")
                    .font(.system(size: 60))
                    .foregroundColor(AppTheme.primaryPurple)
                
                Text("Admin Login")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Enter the admin password to access the management panel")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            VStack(spacing: 16) {
                SecureField("Admin Password", text: $password)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .onSubmit {
                        login()
                    }
                
                Button(action: login) {
                    HStack {
                        Image(systemName: "arrow.right.circle.fill")
                        Text("Login")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(password.isEmpty ? Color.gray : AppTheme.primaryPurple)
                    .cornerRadius(12)
                }
                .disabled(password.isEmpty)
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .alert("Invalid Password", isPresented: $showingErrorAlert) {
            Button("OK") { }
        } message: {
            Text("The password you entered is incorrect. Please try again.")
        }
    }
    
    private func login() {
        if dataManager.loginAdmin(password: password) {
            password = ""
        } else {
            showingErrorAlert = true
            password = ""
        }
    }
}

struct AdminDashboardView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showingAddPost = false
    @State private var showingManagePosts = false
    @State private var showingMaintenanceRequests = false
    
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
    }
    
    private func logout() {
        dataManager.logoutAdmin()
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
                    icon: "list.bulletinboard",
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
