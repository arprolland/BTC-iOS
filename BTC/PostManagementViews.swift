//
//  PostManagementViews.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//  Combined post management views for cleaner organization
//

import SwiftUI

// MARK: - Add Post View
struct AddPostView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var selectedCategory: PostCategory = .announcement
    @State private var content = ""
    @State private var isSubmitting = false
    
    private var isFormValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        !content.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Post Details") {
                    TextField("Title", text: $title)
                    
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(PostCategory.allCases, id: \.self) { category in
                            Label(category.displayName, systemImage: category.icon)
                                .tag(category)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                        Text("Content")
                            .font(.headline)
                        TextEditor(text: $content)
                            .frame(minHeight: 150)
                    }
                }
                
                Section {
                    HStack {
                        Text("Category Preview")
                            .foregroundColor(.secondary)
                        Spacer()
                        CategoryBadge(category: selectedCategory)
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
                    .disabled(!isFormValid || isSubmitting)
                    .fontWeight(.semibold)
                }
            }
            .interactiveDismissDisabled(isSubmitting)
        }
    }
    
    private func submitPost() {
        isSubmitting = true
        
        let post = Post(
            title: title.trimmingCharacters(in: .whitespaces),
            category: selectedCategory,
            content: content.trimmingCharacters(in: .whitespaces)
        )
        
        dataManager.addPost(post)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            dismiss()
        }
    }
}

// MARK: - Manage Posts View
struct ManagePostsView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    @State private var postToEdit: Post?
    @State private var showingDeleteConfirmation = false
    @State private var postToDelete: Post?
    
    var body: some View {
        NavigationView {
            Group {
                if dataManager.posts.isEmpty {
                    EmptyStateView(
                        icon: "doc.text",
                        title: "No Posts",
                        message: "Create your first post to get started"
                    )
                } else {
                    List {
                        ForEach(dataManager.posts) { post in
                            PostRowView(post: post) {
                                postToEdit = post
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    postToDelete = post
                                    showingDeleteConfirmation = true
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                
                                Button {
                                    postToEdit = post
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(AppTheme.updateBlue)
                            }
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Manage Posts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .sheet(item: $postToEdit) { post in
                EditPostView(post: post)
            }
            .alert("Delete Post?", isPresented: $showingDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    if let post = postToDelete {
                        dataManager.deletePost(id: post.id)
                    }
                }
            } message: {
                Text("This action cannot be undone.")
            }
        }
    }
}

// MARK: - Post Row View
struct PostRowView: View {
    let post: Post
    let onEdit: () -> Void
    
    var body: some View {
        Button(action: onEdit) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                HStack {
                    Text(post.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    CategoryBadge(category: post.category)
                }
                
                Text(post.content)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                HStack {
                    Text(post.date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if post.lastEdited != nil {
                        Text("• Edited")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.vertical, AppTheme.Spacing.xxs)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Edit Post View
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
    
    private var isFormValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        !content.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    private var hasChanges: Bool {
        title != post.title ||
        selectedCategory != post.category ||
        content != post.content
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Post Details") {
                    TextField("Title", text: $title)
                    
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(PostCategory.allCases, id: \.self) { category in
                            Label(category.displayName, systemImage: category.icon)
                                .tag(category)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                        Text("Content")
                            .font(.headline)
                        TextEditor(text: $content)
                            .frame(minHeight: 150)
                    }
                }
                
                Section {
                    HStack {
                        Text("Originally Posted")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(post.date)
                            .foregroundColor(.secondary)
                    }
                    
                    if let lastEdited = post.lastEdited {
                        HStack {
                            Text("Last Edited")
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(lastEdited)
                                .foregroundColor(.secondary)
                        }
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
                    .disabled(!isFormValid || !hasChanges || isSubmitting)
                    .fontWeight(.semibold)
                }
            }
            .interactiveDismissDisabled(hasChanges)
        }
    }
    
    private func updatePost() {
        isSubmitting = true
        
        var updatedPost = post
        updatedPost.title = title.trimmingCharacters(in: .whitespaces)
        updatedPost.category = selectedCategory
        updatedPost.content = content.trimmingCharacters(in: .whitespaces)
        
        dataManager.updatePost(updatedPost)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            dismiss()
        }
    }
}

// MARK: - Previews
struct PostManagementViews_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            AddPostView()
                .environmentObject(DataManager.shared)
            
            ManagePostsView()
                .environmentObject(DataManager.shared)
        }
    }
}
