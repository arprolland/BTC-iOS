//
//  AdminSettingsView.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//  Admin settings for contact info and admin management
//

import SwiftUI

// MARK: - App Settings Model
struct AppSettings: Codable {
    var contactPhone: String
    var contactEmail: String
    
    static let `default` = AppSettings(
        contactPhone: "+1 (234) 567-8900",
        contactEmail: "management@example.com"
    )
    
    func toFirestore() -> [String: Any] {
        return [
            "contactPhone": contactPhone,
            "contactEmail": contactEmail
        ]
    }
    
    static func fromFirestore(_ data: [String: Any]) -> AppSettings {
        return AppSettings(
            contactPhone: data["contactPhone"] as? String ?? AppSettings.default.contactPhone,
            contactEmail: data["contactEmail"] as? String ?? AppSettings.default.contactEmail
        )
    }
}

// MARK: - Admin Settings View
struct AdminSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataManager: DataManager
    
    @State private var contactPhone: String = ""
    @State private var contactEmail: String = ""
    @State private var newAdminPhone: String = ""
    @State private var adminPhones: [String] = []
    
    @State private var isLoading = true
    @State private var isSaving = false
    @State private var isAddingAdmin = false
    @State private var showingSaveSuccess = false
    @State private var showingAddAdminSuccess = false
    @State private var showingError = false
    @State private var errorMessage = ""
    @State private var showingDeleteConfirm = false
    @State private var phoneToDelete: String?
    
    private var isValidPhone: Bool {
        let digits = newAdminPhone.filter { $0.isNumber }
        return digits.count == 10
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: AppTheme.Spacing.lg) {
                    if isLoading {
                        ProgressView("Loading settings...")
                            .padding(.top, 50)
                    } else {
                        // Contact Information Section
                        SettingsSection(title: "Contact Information", icon: "phone.circle.fill") {
                            VStack(spacing: AppTheme.Spacing.md) {
                                // Contact Phone with +1 prefix
                                VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                                    HStack(spacing: 4) {
                                        Image(systemName: "phone")
                                            .font(.caption)
                                            .foregroundColor(AppTheme.primaryPurple)
                                        Text("Contact Phone Number")
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                    }
                                    
                                    HStack(spacing: AppTheme.Spacing.sm) {
                                        // US Flag + Code
                                        HStack(spacing: 4) {
                                            Text("🇺🇸")
                                                .font(.title3)
                                            Text("+1")
                                                .font(.body)
                                                .fontWeight(.medium)
                                        }
                                        .padding(.horizontal, AppTheme.Spacing.sm)
                                        .padding(.vertical, AppTheme.Spacing.sm + 2)
                                        .background(Color(.systemGray5))
                                        .cornerRadius(AppTheme.Radius.sm)
                                        
                                        // Phone Number Field
                                        TextField("(555) 123-4567", text: $contactPhone)
                                            .font(.body)
                                            .keyboardType(.phonePad)
                                            .padding(AppTheme.Spacing.sm + 2)
                                            .background(Color(.systemGray6))
                                            .cornerRadius(AppTheme.Radius.sm)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: AppTheme.Radius.sm)
                                                    .stroke(Color(.systemGray4), lineWidth: 1)
                                            )
                                            .onChange(of: contactPhone) { newValue in
                                                contactPhone = formatPhoneNumber(newValue)
                                            }
                                    }
                                }
                                
                                Text("This phone number is displayed to residents on the contact page.")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                StyledInputField(
                                    title: "Contact Email",
                                    text: $contactEmail,
                                    placeholder: "management@example.com",
                                    icon: "envelope",
                                    keyboardType: .emailAddress
                                )
                                
                                Text("This email address is displayed to residents on the contact page.")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                // Save Button
                                Button(action: saveContactInfo) {
                                    HStack {
                                        if isSaving {
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                                .scaleEffect(0.8)
                                        } else {
                                            Image(systemName: "checkmark.circle.fill")
                                        }
                                        Text(isSaving ? "Saving..." : "Save Contact Info")
                                            .fontWeight(.semibold)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(AppTheme.primaryPurple)
                                    .foregroundColor(.white)
                                    .cornerRadius(AppTheme.Radius.md)
                                }
                                .disabled(isSaving)
                            }
                        }
                        
                        // Admin Management Section
                        SettingsSection(title: "Admin Management", icon: "person.badge.shield.checkmark.fill") {
                            VStack(spacing: AppTheme.Spacing.md) {
                                // Add New Admin
                                VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                                    Text("Add New Admin")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    
                                    HStack(spacing: AppTheme.Spacing.sm) {
                                        // US Flag + Code
                                        HStack(spacing: 4) {
                                            Text("🇺🇸")
                                                .font(.title3)
                                            Text("+1")
                                                .font(.body)
                                                .fontWeight(.medium)
                                        }
                                        .padding(.horizontal, AppTheme.Spacing.sm)
                                        .padding(.vertical, AppTheme.Spacing.sm + 2)
                                        .background(Color(.systemGray5))
                                        .cornerRadius(AppTheme.Radius.sm)
                                        
                                        // Phone Number Field
                                        TextField("(555) 123-4567", text: $newAdminPhone)
                                            .font(.body)
                                            .keyboardType(.phonePad)
                                            .padding(AppTheme.Spacing.sm + 2)
                                            .background(Color(.systemGray6))
                                            .cornerRadius(AppTheme.Radius.sm)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: AppTheme.Radius.sm)
                                                    .stroke(Color(.systemGray4), lineWidth: 1)
                                            )
                                            .onChange(of: newAdminPhone) { newValue in
                                                newAdminPhone = formatPhoneNumber(newValue)
                                            }
                                        
                                        Button(action: addAdminPhone) {
                                            if isAddingAdmin {
                                                ProgressView()
                                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                                    .frame(width: 24, height: 24)
                                            } else {
                                                Image(systemName: "plus.circle.fill")
                                                    .font(.title2)
                                            }
                                        }
                                        .frame(width: 50, height: 44)
                                        .background(isValidPhone ? AppTheme.primaryPurple : Color(.systemGray3))
                                        .foregroundColor(.white)
                                        .cornerRadius(AppTheme.Radius.sm)
                                        .disabled(isAddingAdmin || !isValidPhone)
                                    }
                                    
                                    Text("Enter the 10-digit phone number")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Divider()
                                    .padding(.vertical, AppTheme.Spacing.xs)
                                
                                // Current Admins List
                                VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                                    Text("Current Admins")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    
                                    if adminPhones.isEmpty {
                                        Text("No admin phone numbers configured")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                            .padding(.vertical, AppTheme.Spacing.sm)
                                    } else {
                                        ForEach(adminPhones, id: \.self) { phone in
                                            AdminPhoneRow(
                                                phone: phone,
                                                onDelete: {
                                                    phoneToDelete = phone
                                                    showingDeleteConfirm = true
                                                }
                                            )
                                        }
                                    }
                                }
                            }
                        }
                        
                        // Info Section
                        SettingsSection(title: "Information", icon: "info.circle.fill") {
                            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                                InfoRow(label: "App Version", value: "1.0.0")
                                InfoRow(label: "Build", value: "2025.1")
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onTapGesture {
                hideKeyboard()
            }
            .alert("Settings Saved", isPresented: $showingSaveSuccess) {
                Button("OK") { }
            } message: {
                Text("Contact information has been updated successfully.")
            }
            .alert("Admin Added", isPresented: $showingAddAdminSuccess) {
                Button("OK") { }
            } message: {
                Text("The phone number has been added as an admin.")
            }
            .alert("Error", isPresented: $showingError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
            .alert("Remove Admin", isPresented: $showingDeleteConfirm) {
                Button("Cancel", role: .cancel) {
                    phoneToDelete = nil
                }
                Button("Remove", role: .destructive) {
                    if let phone = phoneToDelete {
                        deleteAdminPhone(phone)
                    }
                }
            } message: {
                Text("Are you sure you want to remove this admin phone number?")
            }
            .task {
                await loadSettings()
            }
        }
    }
    
    // MARK: - Actions
    private func loadSettings() async {
        isLoading = true
        
        // Load app settings
        let settings = await dataManager.loadAppSettings()
        
        // Format phone for display (remove +1 and format as (XXX) XXX-XXXX)
        let phoneDigits = settings.contactPhone.filter { $0.isNumber }
        if phoneDigits.count == 11, phoneDigits.hasPrefix("1") {
            let localDigits = String(phoneDigits.dropFirst())
            contactPhone = formatPhoneNumber(localDigits)
        } else if phoneDigits.count == 10 {
            contactPhone = formatPhoneNumber(phoneDigits)
        } else {
            contactPhone = settings.contactPhone
        }
        
        contactEmail = settings.contactEmail
        
        // Load admin phones
        adminPhones = await dataManager.loadAdminPhones()
        
        isLoading = false
    }
    
    private func saveContactInfo() {
        isSaving = true
        
        // Extract digits and prepend +1 for storage
        let phoneDigits = contactPhone.filter { $0.isNumber }
        let formattedPhone = phoneDigits.count == 10 ? "+1\(phoneDigits)" : contactPhone
        
        let settings = AppSettings(
            contactPhone: formattedPhone,
            contactEmail: contactEmail
        )
        
        Task {
            do {
                try await dataManager.saveAppSettings(settings)
                isSaving = false
                showingSaveSuccess = true
            } catch {
                isSaving = false
                errorMessage = "Failed to save settings: \(error.localizedDescription)"
                showingError = true
            }
        }
    }
    
    private func addAdminPhone() {
        guard isValidPhone else { return }
        
        // Extract digits and prepend +1 for US
        let digits = newAdminPhone.filter { $0.isNumber }
        let formattedPhone = "+1\(digits)"
        
        isAddingAdmin = true
        
        Task {
            do {
                try await dataManager.addAdminPhone(formattedPhone)
                adminPhones.append(formattedPhone)
                newAdminPhone = ""
                isAddingAdmin = false
                showingAddAdminSuccess = true
            } catch {
                isAddingAdmin = false
                errorMessage = "Failed to add admin: \(error.localizedDescription)"
                showingError = true
            }
        }
    }
    
    private func formatPhoneNumber(_ input: String) -> String {
        let digits = input.filter { $0.isNumber }
        guard !digits.isEmpty else { return "" }
        
        // Format as (XXX) XXX-XXXX
        var result = ""
        for (index, digit) in digits.prefix(10).enumerated() {
            switch index {
            case 0:
                result += "(\(digit)"
            case 2:
                result += "\(digit)) "
            case 5:
                result += "\(digit)-"
            default:
                result += String(digit)
            }
        }
        return result
    }
    
    private func deleteAdminPhone(_ phone: String) {
        Task {
            do {
                try await dataManager.removeAdminPhone(phone)
                adminPhones.removeAll { $0 == phone }
                phoneToDelete = nil
            } catch {
                errorMessage = "Failed to remove admin: \(error.localizedDescription)"
                showingError = true
            }
        }
    }
}

// MARK: - Settings Section
struct SettingsSection<Content: View>: View {
    let title: String
    let icon: String
    let content: Content
    
    init(title: String, icon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            HStack(spacing: AppTheme.Spacing.xs) {
                Image(systemName: icon)
                    .font(.headline)
                    .foregroundColor(AppTheme.primaryPurple)
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            
            content
        }
        .padding(AppTheme.Spacing.md)
        .background(Color(.systemBackground))
        .cornerRadius(AppTheme.Radius.md)
        .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Admin Phone Row
struct AdminPhoneRow: View {
    let phone: String
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: "person.badge.shield.checkmark")
                .foregroundColor(AppTheme.primaryPurple)
            
            Text(formatPhoneDisplay(phone))
                .font(.body)
            
            Spacer()
            
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
        }
        .padding(AppTheme.Spacing.sm)
        .background(Color(.systemGray6))
        .cornerRadius(AppTheme.Radius.sm)
    }
    
    private func formatPhoneDisplay(_ phone: String) -> String {
        // Simple formatting for display
        let digits = phone.filter { $0.isNumber }
        if digits.count == 11, digits.hasPrefix("1") {
            let areaCode = digits.dropFirst().prefix(3)
            let prefix = digits.dropFirst(4).prefix(3)
            let line = digits.suffix(4)
            return "+1 (\(areaCode)) \(prefix)-\(line)"
        }
        return phone
    }
}

// MARK: - Info Row
struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}

// MARK: - Preview
struct AdminSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        AdminSettingsView()
            .environmentObject(DataManager.shared)
    }
}
