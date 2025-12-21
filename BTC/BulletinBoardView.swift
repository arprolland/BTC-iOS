//
//  BulletinBoardView.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import SwiftUI

struct BulletinBoardView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedCategory: PostCategory? = nil
    @State private var searchText = ""
    @State private var showingRefresh = false
    
    var filteredPosts: [Post] {
        var posts = dataManager.posts
        
        // Filter by category
        if let category = selectedCategory {
            posts = posts.filter { $0.category == category }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            posts = posts.filter { 
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.content.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return posts
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "list.bullet.rectangle")
                            .font(.title2)
                            .foregroundColor(AppTheme.primaryPurple)
                        Text("Announcements")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                    }
                    
                    Text("View the latest community announcements and updates")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.systemBackground))
                
                // Search and Filter
                VStack(spacing: 12) {
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Search posts...", text: $searchText)
                            .textFieldStyle(PlainTextFieldStyle())
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    
                    // Category Filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            CategoryFilterButton(
                                title: "All",
                                isSelected: selectedCategory == nil
                            ) {
                                selectedCategory = nil
                            }
                            
                            ForEach(PostCategory.allCases, id: \.self) { category in
                                CategoryFilterButton(
                                    title: category.displayName,
                                    isSelected: selectedCategory == category
                                ) {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 8)
                .background(Color(.systemBackground))
                
                // Posts List
                if filteredPosts.isEmpty {
                    EmptyStateView()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(filteredPosts) { post in
                                PostCardView(post: post)
                            }
                        }
                        .padding()
                    }
                    .refreshable {
                        await refreshPosts()
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
    
    private func refreshPosts() async {
        showingRefresh = true
        try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second delay
        dataManager.refreshData()
        showingRefresh = false
    }
}

struct CategoryFilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? AppTheme.primaryPurple : Color(.systemGray5))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(15)
        }
    }
}

struct PostCardView: View {
    let post: Post
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(post.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                    
                    CategoryBadge(category: post.category)
                }
                
                Spacer()
            }
            
            // Content
            Text(post.content)
                .font(.body)
                .foregroundColor(.secondary)
                .lineLimit(nil)
                .multilineTextAlignment(.leading)
            
            // Footer
            HStack {
                Text(post.date)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if let lastEdited = post.lastEdited {
                    Text("(Edited: \(lastEdited))")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(categoryColor.opacity(0.3), lineWidth: 2)
        )
    }
    
    private var categoryColor: Color {
        switch post.category {
        case .announcement: return AppTheme.announcementGreen
        case .update: return AppTheme.updateBlue
        case .request: return AppTheme.requestYellow
        case .event: return AppTheme.eventRed
        }
    }
}

struct CategoryBadge: View {
    let category: PostCategory
    
    var body: some View {
        Text(category.displayName)
            .font(.caption)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(categoryColor.opacity(0.2))
            .foregroundColor(categoryColor)
            .cornerRadius(8)
    }
    
    private var categoryColor: Color {
        switch category {
        case .announcement: return AppTheme.announcementGreen
        case .update: return AppTheme.updateBlue
        case .request: return AppTheme.requestYellow
        case .event: return AppTheme.eventRed
        }
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "list.bullet.rectangle")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No posts yet")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("Check back soon for community announcements!")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

struct BulletinBoardView_Previews: PreviewProvider {
    static var previews: some View {
        BulletinBoardView()
            .environmentObject(DataManager.shared)
    }
}
