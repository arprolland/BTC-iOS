//
//  AppTheme.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import SwiftUI

struct AppTheme {
    // MARK: - Colors
    static let primaryPurple = Color(red: 0.4, green: 0.49, blue: 0.92) // #667eea
    static let secondaryPurple = Color(red: 0.46, green: 0.29, blue: 0.64) // #764ba2
    static let gradientPurple = LinearGradient(
        colors: [primaryPurple, secondaryPurple],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Category Colors
    static let announcementGreen = Color(red: 0.16, green: 0.65, blue: 0.27) // #28a745
    static let updateBlue = Color(red: 0.09, green: 0.64, blue: 0.72) // #17a2b8
    static let requestYellow = Color(red: 1.0, green: 0.76, blue: 0.03) // #ffc107
    static let eventRed = Color(red: 0.86, green: 0.21, blue: 0.27) // #dc3545
    
    // Priority Colors
    static let lowPriorityGreen = Color(red: 0.16, green: 0.65, blue: 0.27) // #28a745
    static let mediumPriorityYellow = Color(red: 1.0, green: 0.76, blue: 0.03) // #ffc107
    static let highPriorityOrange = Color(red: 1.0, green: 0.55, blue: 0.0) // #ff8c00
    static let emergencyRed = Color(red: 0.86, green: 0.21, blue: 0.27) // #dc3545
    
    // Status Colors
    static let pendingYellow = Color(red: 1.0, green: 0.76, blue: 0.03) // #ffc107
    static let inProgressBlue = Color(red: 0.09, green: 0.64, blue: 0.72) // #17a2b8
    static let completedGreen = Color(red: 0.16, green: 0.65, blue: 0.27) // #28a745
    static let cancelledRed = Color(red: 0.86, green: 0.21, blue: 0.27) // #dc3545
    
    // MARK: - Typography
    static let largeTitle = Font.largeTitle.weight(.bold)
    static let title = Font.title.weight(.semibold)
    static let headline = Font.headline.weight(.semibold)
    static let body = Font.body
    static let caption = Font.caption.weight(.medium)
    
    // MARK: - Spacing
    static let smallSpacing: CGFloat = 8
    static let mediumSpacing: CGFloat = 16
    static let largeSpacing: CGFloat = 24
    static let extraLargeSpacing: CGFloat = 32
    
    // MARK: - Corner Radius
    static let smallRadius: CGFloat = 8
    static let mediumRadius: CGFloat = 12
    static let largeRadius: CGFloat = 16
    
    // MARK: - Shadow
    static let cardShadow = Color.black.opacity(0.1)
    static let shadowRadius: CGFloat = 4
    static let shadowOffset = CGSize(width: 0, height: 2)
}

// MARK: - Color Extensions
extension Color {
    static let appPrimary = AppTheme.primaryPurple
    static let appSecondary = AppTheme.secondaryPurple
    static let appGradient = AppTheme.gradientPurple
}

// MARK: - View Extensions
extension View {
    func appCardStyle() -> some View {
        self
            .background(Color(.systemBackground))
            .cornerRadius(AppTheme.mediumRadius)
            .shadow(
                color: AppTheme.cardShadow,
                radius: AppTheme.shadowRadius,
                x: AppTheme.shadowOffset.width,
                y: AppTheme.shadowOffset.height
            )
    }
    
    func appButtonStyle(color: Color = AppTheme.primaryPurple) -> some View {
        self
            .foregroundColor(.white)
            .padding()
            .background(color)
            .cornerRadius(AppTheme.mediumRadius)
            .shadow(
                color: color.opacity(0.3),
                radius: 4,
                x: 0,
                y: 2
            )
    }
    
    func appGradientButton() -> some View {
        self
            .foregroundColor(.white)
            .padding()
            .background(AppTheme.gradientPurple)
            .cornerRadius(AppTheme.mediumRadius)
            .shadow(
                color: AppTheme.primaryPurple.opacity(0.3),
                radius: 4,
                x: 0,
                y: 2
            )
    }
}

