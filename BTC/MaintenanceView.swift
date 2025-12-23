//
//  MaintenanceView.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//  Optimized with cleaner form handling, better styling, and keyboard dismissal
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
                PageHeader(
                    title: "Maintenance Request",
                    subtitle: "Submit a maintenance request for your unit",
                    icon: "wrench.and.screwdriver"
                )
                
                ScrollView {
                    MaintenanceRequestForm { request in
                        dataManager.addMaintenanceRequest(request)
                        showingSuccessAlert = true
                    } onError: { message in
                        errorMessage = message
                        showingErrorAlert = true
                    }
                    .padding()
                }
            }
            .navigationBarHidden(true)
            .onTapGesture {
                hideKeyboard()
            }
            .alert("Request Submitted!", isPresented: $showingSuccessAlert) {
                Button("OK") { }
            } message: {
                Text("Your maintenance request has been submitted successfully. Our team will contact you soon.")
            }
            .alert("Error", isPresented: $showingErrorAlert) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }
}

// MARK: - Building Enum
enum Building: String, CaseIterable, Hashable {
    case varsity = "Varsity"
    case campus = "Campus"
    
    var displayName: String {
        rawValue
    }
}

// MARK: - Maintenance Request Form
struct MaintenanceRequestForm: View {
    let onSubmit: (MaintenanceRequest) -> Void
    let onError: (String) -> Void
    
    @State private var name = ""
    @State private var phone = ""
    @State private var selectedBuilding: Building? = nil
    @State private var unitNumber = ""
    @State private var selectedIssueType: IssueType? = nil
    @State private var selectedPriority: Priority? = nil
    @State private var description = ""
    @State private var selectedPreferredTime: PreferredTime? = nil
    @State private var isSubmitting = false
    
    @FocusState private var focusedField: Field?
    
    enum Field {
        case name, phone, location, description
    }
    
    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !phone.trimmingCharacters(in: .whitespaces).isEmpty &&
        selectedBuilding != nil &&
        !unitNumber.trimmingCharacters(in: .whitespaces).isEmpty &&
        !description.trimmingCharacters(in: .whitespaces).isEmpty &&
        selectedIssueType != nil &&
        selectedPriority != nil &&
        selectedPreferredTime != nil
    }
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            // Contact Information Section
            FormCard(title: "Contact Information", icon: "person.fill") {
                VStack(spacing: AppTheme.Spacing.md) {
                    // Full Name
                    StyledInputField(
                        title: "Full Name",
                        text: $name,
                        placeholder: "Enter your full name",
                        icon: "person",
                        isRequired: true
                    )
                    .focused($focusedField, equals: .name)
                    
                    // Phone Number
                    StyledInputField(
                        title: "Phone Number",
                        text: $phone,
                        placeholder: "(555) 123-4567",
                        icon: "phone",
                        keyboardType: .phonePad,
                        isRequired: true
                    )
                    .focused($focusedField, equals: .phone)
                    .onChange(of: phone) { newValue in
                        phone = formatPhoneNumber(newValue)
                    }
                    
                    // Building
                    StyledOptionalPicker(
                        title: "Building",
                        selection: $selectedBuilding,
                        options: Building.allCases,
                        placeholder: "Select building...",
                        icon: "building.2",
                        isRequired: true
                    ) { building in
                        building.displayName
                    }
                    
                    // Unit Number
                    StyledInputField(
                        title: "Unit / Apartment Number",
                        text: $unitNumber,
                        placeholder: "e.g., 101, A-205",
                        icon: "door.left.hand.open",
                        isRequired: true
                    )
                    .focused($focusedField, equals: .location)
                }
            }
            
            // Issue Details Section
            FormCard(title: "Issue Details", icon: "exclamationmark.triangle.fill") {
                VStack(spacing: AppTheme.Spacing.md) {
                    // Issue Type
                    StyledOptionalPicker(
                        title: "Issue Type",
                        selection: $selectedIssueType,
                        options: IssueType.allCases,
                        placeholder: "Select issue type...",
                        icon: "tag",
                        isRequired: true
                    ) { type in
                        type.displayName
                    }
                    
                    // Priority
                    StyledOptionalPicker(
                        title: "Priority Level",
                        selection: $selectedPriority,
                        options: Priority.allCases,
                        placeholder: "Select priority...",
                        icon: "flag",
                        isRequired: true
                    ) { priority in
                        priority.fullDescription
                    }
                    
                    // Description
                    StyledTextArea(
                        title: "Description of Issue",
                        text: $description,
                        placeholder: "Please describe the issue in detail. Include any relevant information that might help our maintenance team...",
                        icon: "text.alignleft",
                        isRequired: true
                    )
                    .focused($focusedField, equals: .description)
                }
            }
            
            // Scheduling Section
            FormCard(title: "Scheduling", icon: "calendar") {
                StyledOptionalPicker(
                    title: "Preferred Contact Time",
                    selection: $selectedPreferredTime,
                    options: PreferredTime.allCases,
                    placeholder: "Select preferred time...",
                    icon: "clock",
                    isRequired: true
                ) { time in
                    time.displayName
                }
            }
            
            // Submit Button
            VStack(spacing: AppTheme.Spacing.sm) {
                Button(action: submitRequest) {
                    HStack(spacing: AppTheme.Spacing.sm) {
                        if isSubmitting {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "paperplane.fill")
                        }
                        Text(isSubmitting ? "Submitting..." : "Submit Request")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(isFormValid && !isSubmitting ? AppTheme.primaryPurple : Color(.systemGray3))
                    .foregroundColor(.white)
                    .cornerRadius(AppTheme.Radius.md)
                    .shadow(color: isFormValid ? AppTheme.primaryPurple.opacity(0.3) : .clear, radius: 4, x: 0, y: 2)
                }
                .disabled(!isFormValid || isSubmitting)
                .animation(.easeInOut(duration: 0.2), value: isFormValid)
                
                Text("Your request will be reviewed by our maintenance team")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, AppTheme.Spacing.sm)
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    focusedField = nil
                }
                .fontWeight(.semibold)
            }
        }
    }
    
    private func formatPhoneNumber(_ input: String) -> String {
        let digits = input.filter { $0.isNumber }
        guard !digits.isEmpty else { return "" }
        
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
    
    private func submitRequest() {
        guard isFormValid,
              let building = selectedBuilding,
              let issueType = selectedIssueType,
              let priority = selectedPriority,
              let preferredTime = selectedPreferredTime else {
            onError("Please fill in all required fields")
            return
        }
        
        focusedField = nil
        isSubmitting = true
        
        // Combine building and unit number for location
        let location = "\(building.displayName) - \(unitNumber.trimmingCharacters(in: .whitespaces))"
        
        let request = MaintenanceRequest(
            name: name.trimmingCharacters(in: .whitespaces),
            phone: phone.trimmingCharacters(in: .whitespaces),
            location: location,
            issueType: issueType,
            priority: priority,
            description: description.trimmingCharacters(in: .whitespaces),
            preferredTime: preferredTime
        )
        
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            onSubmit(request)
            resetForm()
            isSubmitting = false
        }
    }
    
    private func resetForm() {
        name = ""
        phone = ""
        selectedBuilding = nil
        unitNumber = ""
        selectedIssueType = nil
        selectedPriority = nil
        description = ""
        selectedPreferredTime = nil
    }
}

// MARK: - Form Card Container
struct FormCard<Content: View>: View {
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
            // Section Header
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

// MARK: - Styled Input Field
struct StyledInputField: View {
    let title: String
    @Binding var text: String
    var placeholder: String = ""
    var icon: String? = nil
    var keyboardType: UIKeyboardType = .default
    var isRequired: Bool = false
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            // Label
            HStack(spacing: 4) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.caption)
                        .foregroundColor(AppTheme.primaryPurple)
                }
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                if isRequired {
                    Text("*")
                        .foregroundColor(.red)
                        .font(.subheadline)
                }
            }
            
            // Input Field
            HStack {
                TextField(placeholder, text: $text)
                    .font(.body)
                    .keyboardType(keyboardType)
                    .focused($isFocused)
                
                if !text.isEmpty {
                    Button(action: { text = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Color(.systemGray3))
                    }
                }
            }
            .padding(AppTheme.Spacing.sm + 2)
            .background(Color(.systemGray6))
            .cornerRadius(AppTheme.Radius.sm)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.sm)
                    .stroke(isFocused ? AppTheme.primaryPurple : Color(.systemGray4), lineWidth: isFocused ? 2 : 1)
            )
            .animation(.easeInOut(duration: 0.2), value: isFocused)
        }
    }
}

// MARK: - Styled Text Area
struct StyledTextArea: View {
    let title: String
    @Binding var text: String
    var placeholder: String = ""
    var icon: String? = nil
    var isRequired: Bool = false
    var minHeight: CGFloat = 120
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            // Label
            HStack(spacing: 4) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.caption)
                        .foregroundColor(AppTheme.primaryPurple)
                }
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                if isRequired {
                    Text("*")
                        .foregroundColor(.red)
                        .font(.subheadline)
                }
            }
            
            // Text Area
            ZStack(alignment: .topLeading) {
                if text.isEmpty && !isFocused {
                    Text(placeholder)
                        .font(.body)
                        .foregroundColor(Color(.placeholderText))
                        .padding(.horizontal, AppTheme.Spacing.sm + 2)
                        .padding(.vertical, AppTheme.Spacing.sm + 6)
                }
                
                TextEditor(text: $text)
                    .font(.body)
                    .focused($isFocused)
                    .padding(AppTheme.Spacing.xs)
                    .frame(minHeight: minHeight)
                    .scrollContentBackground(.hidden)
            }
            .background(Color(.systemGray6))
            .cornerRadius(AppTheme.Radius.sm)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.sm)
                    .stroke(isFocused ? AppTheme.primaryPurple : Color(.systemGray4), lineWidth: isFocused ? 2 : 1)
            )
            .animation(.easeInOut(duration: 0.2), value: isFocused)
        }
    }
}

// MARK: - Styled Optional Picker Field
struct StyledOptionalPicker<T: CaseIterable & Hashable>: View {
    let title: String
    @Binding var selection: T?
    let options: [T]
    var placeholder: String = "Select..."
    var icon: String? = nil
    var isRequired: Bool = false
    let displayName: (T) -> String
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            // Label
            HStack(spacing: 4) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.caption)
                        .foregroundColor(AppTheme.primaryPurple)
                }
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                if isRequired {
                    Text("*")
                        .foregroundColor(.red)
                        .font(.subheadline)
                }
            }
            
            // Picker Menu
            Menu {
                ForEach(options, id: \.self) { option in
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
                    if let selected = selection {
                        Text(displayName(selected))
                            .font(.body)
                            .foregroundColor(.primary)
                    } else {
                        Text(placeholder)
                            .font(.body)
                            .foregroundColor(Color(.placeholderText))
                    }
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(AppTheme.Spacing.sm + 2)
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

// MARK: - Styled Picker Field (Non-optional)
struct StyledPickerField<T: CaseIterable & Hashable>: View {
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
                        .font(.caption)
                        .foregroundColor(AppTheme.primaryPurple)
                }
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                if isRequired {
                    Text("*")
                        .foregroundColor(.red)
                        .font(.subheadline)
                }
            }
            
            // Picker Menu
            Menu {
                ForEach(Array(T.allCases) as! [T], id: \.self) { option in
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
                .padding(AppTheme.Spacing.sm + 2)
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

// MARK: - Preview
struct MaintenanceView_Previews: PreviewProvider {
    static var previews: some View {
        MaintenanceView()
            .environmentObject(DataManager.shared)
    }
}
