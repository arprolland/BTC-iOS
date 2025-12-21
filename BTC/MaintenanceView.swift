//
//  MaintenanceView.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import SwiftUI

struct MaintenanceView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showingSuccessAlert = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "wrench.and.screwdriver")
                            .font(.title2)
                            .foregroundColor(AppTheme.primaryPurple)
                        Text("Maintenance Requests")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                    }
                    
                    Text("Submit a maintenance request for your unit")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.systemBackground))
                
                // Form
                ScrollView {
                    MaintenanceRequestForm(
                        onSubmit: handleMaintenanceSubmission,
                        showingSuccessAlert: $showingSuccessAlert,
                        showingErrorAlert: $showingErrorAlert,
                        errorMessage: $errorMessage
                    )
                    .padding()
                }
            }
            .navigationBarHidden(true)
            .alert("Success", isPresented: $showingSuccessAlert) {
                Button("OK") { }
            } message: {
                Text("Maintenance request submitted successfully!")
            }
            .alert("Error", isPresented: $showingErrorAlert) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private func handleMaintenanceSubmission(_ request: MaintenanceRequest) {
        dataManager.addMaintenanceRequest(request)
        showingSuccessAlert = true
    }
}

struct MaintenanceRequestForm: View {
    let onSubmit: (MaintenanceRequest) -> Void
    @Binding var showingSuccessAlert: Bool
    @Binding var showingErrorAlert: Bool
    @Binding var errorMessage: String
    
    @State private var name = ""
    @State private var phone = ""
    @State private var location = ""
    @State private var selectedIssueType: IssueType?
    @State private var selectedPriority: Priority?
    @State private var description = ""
    @State private var selectedPreferredTime: PreferredTime?
    @State private var isSubmitting = false
    
    var body: some View {
        VStack(spacing: 16) {
            // Personal Information Card
            VStack(alignment: .leading, spacing: 12) {
                Text("Personal Information")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                VStack(spacing: 16) {
                    FormField(title: "Full Name", text: $name, placeholder: "Enter your full name")
                    FormField(title: "Phone Number", text: $phone, placeholder: "Enter your phone number")
                        .keyboardType(.phonePad)
                    FormField(title: "Unit Number", text: $location, placeholder: "Enter your unit number")
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
            
            // Issue Details Card
            VStack(alignment: .leading, spacing: 12) {
                Text("Issue Details")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                VStack(spacing: 16) {
                    FormPicker(
                        title: "Issue Type",
                        selection: $selectedIssueType,
                        options: IssueType.allCases,
                        placeholder: "Select Issue Type"
                    )
                    
                    FormPicker(
                        title: "Priority",
                        selection: $selectedPriority,
                        options: Priority.allCases,
                        placeholder: "Select Priority"
                    )
                    
                    FormTextArea(
                        title: "Description of Issue",
                        text: $description,
                        placeholder: "Please describe the issue in detail..."
                    )
                    
                    FormPicker(
                        title: "Preferred Contact Time",
                        selection: $selectedPreferredTime,
                        options: PreferredTime.allCases,
                        placeholder: "Select Preferred Time"
                    )
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
            
            // Submit Button Card
            VStack(spacing: 12) {
                Button(action: submitRequest) {
                    HStack {
                        if isSubmitting {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "paperplane.fill")
                        }
                        Text(isSubmitting ? "Submitting..." : "Submit Request")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(isFormValid ? AppTheme.primaryPurple : Color.gray)
                    .cornerRadius(12)
                }
                .disabled(!isFormValid || isSubmitting)
                
                // Test notification button (for development/testing)
                Button(action: {
                    NotificationManager.shared.sendMaintenanceRequestNotification()
                }) {
                    HStack {
                        Image(systemName: "bell.fill")
                        Text("Test Maintenance Notification")
                    }
                    .font(.subheadline)
                    .foregroundColor(AppTheme.requestYellow)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(AppTheme.requestYellow, lineWidth: 1)
                    )
                    .cornerRadius(8)
                }
                
                Text("Your request will be reviewed by our maintenance team")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
    }
    
    private var isFormValid: Bool {
        !name.isEmpty &&
        !phone.isEmpty &&
        !location.isEmpty &&
        selectedIssueType != nil &&
        selectedPriority != nil &&
        !description.isEmpty &&
        selectedPreferredTime != nil
    }
    
    private func submitRequest() {
        guard isFormValid else {
            errorMessage = "Please fill in all required fields"
            showingErrorAlert = true
            return
        }
        
        isSubmitting = true
        
        let request = MaintenanceRequest(
            name: name,
            phone: phone,
            location: location,
            issueType: selectedIssueType!,
            priority: selectedPriority!,
            description: description,
            preferredTime: selectedPreferredTime!
        )
        
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            onSubmit(request)
            resetForm()
            isSubmitting = false
        }
    }
    
    private func resetForm() {
        name = ""
        phone = ""
        location = ""
        selectedIssueType = nil
        selectedPriority = nil
        description = ""
        selectedPreferredTime = nil
    }
}


struct FormField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            TextField(placeholder, text: $text)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(keyboardType)
        }
    }
}

struct FormTextArea: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            TextEditor(text: $text)
                .frame(minHeight: 100)
                .padding(8)
                .background(Color(.systemGray6))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(.systemGray4), lineWidth: 1)
                )
        }
    }
}

struct FormPicker<T: CaseIterable & Hashable & RawRepresentable & DisplayNameProvider>: View where T.RawValue == String {
    let title: String
    @Binding var selection: T?
    let options: [T]
    let placeholder: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Menu {
                ForEach(options, id: \.self) { option in
                    Button(option.displayName) {
                        selection = option
                    }
                }
            } label: {
                HStack {
                    Text(selection?.displayName ?? placeholder)
                        .foregroundColor(selection == nil ? .secondary : .primary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(.systemGray4), lineWidth: 1)
                )
            }
        }
    }
}

struct MaintenanceView_Previews: PreviewProvider {
    static var previews: some View {
        MaintenanceView()
            .environmentObject(DataManager.shared)
    }
}
