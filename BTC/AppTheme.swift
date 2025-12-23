//
//  AppTheme.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//  Optimized with better organization and reusable styles
//

import SwiftUI

// MARK: - App Theme Configuration
struct AppTheme {
    
    // MARK: - Brand Colors
    static let primaryPurple = Color(hex: "667eea")
    static let secondaryPurple = Color(hex: "764ba2")
    
    static let gradientPurple = LinearGradient(
        colors: [primaryPurple, secondaryPurple],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // MARK: - Category Colors
    static let announcementGreen = Color(hex: "28a745")
    static let updateBlue = Color(hex: "17a2b8")
    static let requestYellow = Color(hex: "ffc107")
    static let eventRed = Color(hex: "dc3545")
    
    // MARK: - Priority Colors
    static let lowPriorityGreen = Color(hex: "28a745")
    static let mediumPriorityYellow = Color(hex: "ffc107")
    static let highPriorityOrange = Color(hex: "ff8c00")
    static let emergencyRed = Color(hex: "dc3545")
    
    // MARK: - Status Colors
    static let pendingYellow = Color(hex: "ffc107")
    static let inProgressBlue = Color(hex: "17a2b8")
    static let completedGreen = Color(hex: "28a745")
    static let cancelledRed = Color(hex: "dc3545")
    
    // MARK: - Semantic Colors
    static let success = completedGreen
    static let warning = mediumPriorityYellow
    static let error = emergencyRed
    static let info = updateBlue
    
    // MARK: - Typography
    struct Typography {
        static let largeTitle = Font.largeTitle.weight(.bold)
        static let title = Font.title.weight(.semibold)
        static let title2 = Font.title2.weight(.semibold)
        static let headline = Font.headline.weight(.semibold)
        static let body = Font.body
        static let callout = Font.callout
        static let subheadline = Font.subheadline
        static let caption = Font.caption.weight(.medium)
        static let caption2 = Font.caption2
    }
    
    // MARK: - Spacing
    struct Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }
    
    // MARK: - Corner Radius
    struct Radius {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let full: CGFloat = 9999
    }
    
    // MARK: - Shadows
    struct Shadow {
        static let color = Color.black.opacity(0.1)
        static let radius: CGFloat = 4
        static let offset = CGSize(width: 0, height: 2)
        
        static let light = (color: Color.black.opacity(0.05), radius: CGFloat(2), offset: CGSize(width: 0, height: 1))
        static let medium = (color: Color.black.opacity(0.1), radius: CGFloat(4), offset: CGSize(width: 0, height: 2))
        static let heavy = (color: Color.black.opacity(0.15), radius: CGFloat(8), offset: CGSize(width: 0, height: 4))
    }
    
    // MARK: - Animation
    struct Animation {
        static let quick = SwiftUI.Animation.easeInOut(duration: 0.15)
        static let normal = SwiftUI.Animation.easeInOut(duration: 0.25)
        static let slow = SwiftUI.Animation.easeInOut(duration: 0.4)
        static let spring = SwiftUI.Animation.spring(response: 0.3, dampingFraction: 0.7)
    }
}

// MARK: - Color Extension for Hex Support
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    // Convenience accessors
    static let appPrimary = AppTheme.primaryPurple
    static let appSecondary = AppTheme.secondaryPurple
}

// MARK: - View Modifiers
struct CardStyle: ViewModifier {
    var padding: CGFloat = AppTheme.Spacing.md
    
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color(.systemBackground))
            .cornerRadius(AppTheme.Radius.md)
            .shadow(
                color: AppTheme.Shadow.medium.color,
                radius: AppTheme.Shadow.medium.radius,
                x: AppTheme.Shadow.medium.offset.width,
                y: AppTheme.Shadow.medium.offset.height
            )
    }
}

struct PrimaryButtonStyle: ViewModifier {
    var color: Color = AppTheme.primaryPurple
    var isDisabled: Bool = false
    
    func body(content: Content) -> some View {
        content
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(isDisabled ? Color.gray : color)
            .cornerRadius(AppTheme.Radius.md)
            .shadow(
                color: (isDisabled ? Color.gray : color).opacity(0.3),
                radius: 4,
                x: 0,
                y: 2
            )
    }
}

struct SecondaryButtonStyle: ViewModifier {
    var color: Color = AppTheme.primaryPurple
    
    func body(content: Content) -> some View {
        content
            .font(.headline)
            .foregroundColor(color)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.clear)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.md)
                    .stroke(color, lineWidth: 1.5)
            )
    }
}

struct GradientButtonStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(AppTheme.gradientPurple)
            .cornerRadius(AppTheme.Radius.md)
            .shadow(
                color: AppTheme.primaryPurple.opacity(0.3),
                radius: 4,
                x: 0,
                y: 2
            )
    }
}

struct BadgeStyle: ViewModifier {
    var color: Color
    var size: BadgeSize = .medium
    
    enum BadgeSize {
        case small, medium, large
        
        var font: Font {
            switch self {
            case .small: return .caption2
            case .medium: return .caption
            case .large: return .subheadline
            }
        }
        
        var horizontalPadding: CGFloat {
            switch self {
            case .small: return 6
            case .medium: return 8
            case .large: return 12
            }
        }
        
        var verticalPadding: CGFloat {
            switch self {
            case .small: return 2
            case .medium: return 4
            case .large: return 6
            }
        }
    }
    
    func body(content: Content) -> some View {
        content
            .font(size.font)
            .fontWeight(.medium)
            .padding(.horizontal, size.horizontalPadding)
            .padding(.vertical, size.verticalPadding)
            .background(color.opacity(0.2))
            .foregroundColor(color)
            .cornerRadius(AppTheme.Radius.sm)
    }
}

struct InputFieldStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(AppTheme.Radius.sm)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.sm)
                    .stroke(Color(.systemGray4), lineWidth: 1)
            )
    }
}

// MARK: - View Extensions
extension View {
    func appCardStyle(padding: CGFloat = AppTheme.Spacing.md) -> some View {
        modifier(CardStyle(padding: padding))
    }
    
    func appPrimaryButton(color: Color = AppTheme.primaryPurple, isDisabled: Bool = false) -> some View {
        modifier(PrimaryButtonStyle(color: color, isDisabled: isDisabled))
    }
    
    func appSecondaryButton(color: Color = AppTheme.primaryPurple) -> some View {
        modifier(SecondaryButtonStyle(color: color))
    }
    
    func appGradientButton() -> some View {
        modifier(GradientButtonStyle())
    }
    
    func appBadge(color: Color, size: BadgeStyle.BadgeSize = .medium) -> some View {
        modifier(BadgeStyle(color: color, size: size))
    }
    
    func appInputField() -> some View {
        modifier(InputFieldStyle())
    }
    
    // Legacy compatibility
    func appButtonStyle(color: Color = AppTheme.primaryPurple) -> some View {
        self
            .foregroundColor(.white)
            .padding()
            .background(color)
            .cornerRadius(AppTheme.Radius.md)
            .shadow(
                color: color.opacity(0.3),
                radius: 4,
                x: 0,
                y: 2
            )
    }
}

// MARK: - Reusable Components
struct LoadingIndicator: View {
    var message: String = "Loading..."
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            ProgressView()
                .scaleEffect(1.2)
            Text(message)
                .font(AppTheme.Typography.caption)
                .foregroundColor(.secondary)
        }
    }
}

struct EmptyStateView: View {
    var icon: String
    var title: String
    var message: String
    var actionTitle: String?
    var action: (() -> Void)?
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text(title)
                .font(AppTheme.Typography.title2)
                .foregroundColor(.primary)
            
            Text(message)
                .font(AppTheme.Typography.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .appPrimaryButton()
                }
                .padding(.top, AppTheme.Spacing.sm)
            }
        }
        .padding(AppTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct SectionHeader: View {
    var title: String
    var icon: String?
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.xs) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(AppTheme.primaryPurple)
            }
            Text(title)
                .font(.largeTitle)
                .fontWeight(.bold)
        }
    }
}

// MARK: - Keyboard Helpers
extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    func dismissKeyboardOnTap() -> some View {
        self.gesture(
            TapGesture().onEnded { _ in
                hideKeyboard()
            }
        )
    }
    
    func withKeyboardDoneButton() -> some View {
        self.toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    hideKeyboard()
                }
                .fontWeight(.semibold)
            }
        }
    }
}

// MARK: - Styled Form Components
struct StyledTextField: View {
    let title: String
    @Binding var text: String
    var placeholder: String = ""
    var icon: String? = nil
    var keyboardType: UIKeyboardType = .default
    var isRequired: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            // Label
            HStack(spacing: 4) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.subheadline)
                        .foregroundColor(AppTheme.primaryPurple)
                }
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                if isRequired {
                    Text("*")
                        .foregroundColor(.red)
                }
            }
            
            // Text Field
            TextField(placeholder.isEmpty ? title : placeholder, text: $text)
                .font(.body)
                .padding(AppTheme.Spacing.sm)
                .background(Color(.systemGray6))
                .cornerRadius(AppTheme.Radius.sm)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.sm)
                        .stroke(Color(.systemGray4), lineWidth: 1)
                )
                .keyboardType(keyboardType)
        }
    }
}

struct StyledTextEditor: View {
    let title: String
    @Binding var text: String
    var placeholder: String = ""
    var icon: String? = nil
    var minHeight: CGFloat = 120
    var isRequired: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            // Label
            HStack(spacing: 4) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.subheadline)
                        .foregroundColor(AppTheme.primaryPurple)
                }
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                if isRequired {
                    Text("*")
                        .foregroundColor(.red)
                }
            }
            
            // Text Editor with placeholder
            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text(placeholder.isEmpty ? "Enter \(title.lowercased())..." : placeholder)
                        .font(.body)
                        .foregroundColor(Color(.placeholderText))
                        .padding(.horizontal, AppTheme.Spacing.sm)
                        .padding(.vertical, AppTheme.Spacing.sm + 8)
                }
                
                TextEditor(text: $text)
                    .font(.body)
                    .padding(AppTheme.Spacing.xs)
                    .frame(minHeight: minHeight)
                    .scrollContentBackground(.hidden)
                    .background(Color(.systemGray6))
            }
            .cornerRadius(AppTheme.Radius.sm)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.sm)
                    .stroke(Color(.systemGray4), lineWidth: 1)
            )
        }
    }
}

struct StyledPicker<T: Hashable & CaseIterable & RawRepresentable>: View where T.RawValue == String, T: Identifiable {
    let title: String
    @Binding var selection: T
    var icon: String? = nil
    var isRequired: Bool = false
    let displayName: (T) -> String
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            // Label
            HStack(spacing: 4) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.subheadline)
                        .foregroundColor(AppTheme.primaryPurple)
                }
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                if isRequired {
                    Text("*")
                        .foregroundColor(.red)
                }
            }
            
            // Picker
            Menu {
                ForEach(Array(T.allCases), id: \.self) { option in
                    Button(action: { selection = option }) {
                        HStack {
                            Text(displayName(option))
                            if selection == option {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack {
                    Text(displayName(selection))
                        .font(.body)
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(AppTheme.Spacing.sm)
                .background(Color(.systemGray6))
                .cornerRadius(AppTheme.Radius.sm)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.sm)
                        .stroke(Color(.systemGray4), lineWidth: 1)
                )
            }
        }
    }
}

struct StyledFormSection<Content: View>: View {
    let title: String?
    let icon: String?
    let content: Content
    
    init(title: String? = nil, icon: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            if let title = title {
                HStack(spacing: AppTheme.Spacing.xs) {
                    if let icon = icon {
                        Image(systemName: icon)
                            .foregroundColor(AppTheme.primaryPurple)
                    }
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                }
            }
            
            content
        }
        .padding(AppTheme.Spacing.md)
        .background(Color(.systemBackground))
        .cornerRadius(AppTheme.Radius.md)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}
