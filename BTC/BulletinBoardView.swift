//
//  BulletinBoardView.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//  Optimized with reusable components and cleaner code
//

import SwiftUI

struct BulletinBoardView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedCategory: PostCategory?
    @State private var searchText = ""
    
    private var filteredPosts: [Post] {
        var posts = dataManager.posts
        
        if let category = selectedCategory {
            posts = posts.filter { $0.category == category }
        }
        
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
                PageHeader(
                    title: "Announcements",
                    subtitle: "View the latest community announcements and updates",
                    icon: "list.bullet.rectangle"
                )
                
                // Search and Filter
                VStack(spacing: AppTheme.Spacing.sm) {
                    SearchBar(text: $searchText, placeholder: "Search posts...")
                    
                    CategoryFilterBar(
                        selectedCategory: $selectedCategory,
                        categories: PostCategory.allCases
                    )
                }
                .padding(.horizontal)
                .padding(.bottom, AppTheme.Spacing.xs)
                .background(Color(.systemBackground))
                
                // Posts List
                if filteredPosts.isEmpty {
                    EmptyStateView(
                        icon: "list.bullet.rectangle",
                        title: "No posts yet",
                        message: "Check back soon for community announcements!"
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: AppTheme.Spacing.md) {
                            ForEach(filteredPosts) { post in
                                PostCardView(post: post)
                            }
                        }
                        .padding()
                    }
                    .refreshable {
                        await dataManager.refreshData()
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Page Header
struct PageHeader: View {
    let title: String
    let subtitle: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(AppTheme.primaryPurple)
                Text(title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
            }
            
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
    }
}

// MARK: - Search Bar
struct SearchBar: View {
    @Binding var text: String
    let placeholder: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField(placeholder, text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, AppTheme.Spacing.sm)
        .padding(.vertical, AppTheme.Spacing.xs)
        .background(Color(.systemGray6))
        .cornerRadius(AppTheme.Radius.sm)
    }
}

// MARK: - Category Filter Bar
struct CategoryFilterBar: View {
    @Binding var selectedCategory: PostCategory?
    let categories: [PostCategory]
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.xs) {
                FilterChip(
                    title: "All",
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }
                
                ForEach(categories, id: \.self) { category in
                    FilterChip(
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
}

// MARK: - Filter Chip
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, AppTheme.Spacing.sm)
                .padding(.vertical, AppTheme.Spacing.xxs + 2)
                .background(isSelected ? AppTheme.primaryPurple : Color(.systemGray5))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(AppTheme.Radius.xl)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Post Card View
struct PostCardView: View {
    let post: Post
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.xxs) {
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
        .cornerRadius(AppTheme.Radius.md)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.md)
                .stroke(post.category.color.opacity(0.3), lineWidth: 2)
        )
    }
}

// MARK: - Category Badge
struct CategoryBadge: View {
    let category: PostCategory
    
    var body: some View {
        Text(category.displayName)
            .appBadge(color: category.color)
    }
}

// MARK: - Preview
struct BulletinBoardView_Previews: PreviewProvider {
    static var previews: some View {
        BulletinBoardView()
            .environmentObject(DataManager.shared)
    }
}