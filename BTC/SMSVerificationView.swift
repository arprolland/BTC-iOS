//
//  SMSVerificationView.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//  Optimized with country code picker and cleaner UI flow
//

import SwiftUI

// MARK: - Country Code Model
struct CountryCode: Identifiable, Hashable {
    let id = UUID()
    let flag: String
    let name: String
    let code: String
    
    var displayText: String {
        "\(flag) \(code)"
    }
    
    var fullDisplay: String {
        "\(flag) \(name) (\(code))"
    }
    
    static let allCountries: [CountryCode] = [
        CountryCode(flag: "🇺🇸", name: "United States", code: "+1"),
        CountryCode(flag: "🇨🇦", name: "Canada", code: "+1"),
        CountryCode(flag: "🇬🇧", name: "United Kingdom", code: "+44"),
        CountryCode(flag: "🇦🇺", name: "Australia", code: "+61"),
        CountryCode(flag: "🇩🇪", name: "Germany", code: "+49"),
        CountryCode(flag: "🇫🇷", name: "France", code: "+33"),
        CountryCode(flag: "🇮🇹", name: "Italy", code: "+39"),
        CountryCode(flag: "🇪🇸", name: "Spain", code: "+34"),
        CountryCode(flag: "🇲🇽", name: "Mexico", code: "+52"),
        CountryCode(flag: "🇧🇷", name: "Brazil", code: "+55"),
        CountryCode(flag: "🇯🇵", name: "Japan", code: "+81"),
        CountryCode(flag: "🇰🇷", name: "South Korea", code: "+82"),
        CountryCode(flag: "🇨🇳", name: "China", code: "+86"),
        CountryCode(flag: "🇮🇳", name: "India", code: "+91"),
        CountryCode(flag: "🇷🇺", name: "Russia", code: "+7"),
        CountryCode(flag: "🇳🇱", name: "Netherlands", code: "+31"),
        CountryCode(flag: "🇧🇪", name: "Belgium", code: "+32"),
        CountryCode(flag: "🇨🇭", name: "Switzerland", code: "+41"),
        CountryCode(flag: "🇦🇹", name: "Austria", code: "+43"),
        CountryCode(flag: "🇸🇪", name: "Sweden", code: "+46"),
        CountryCode(flag: "🇳🇴", name: "Norway", code: "+47"),
        CountryCode(flag: "🇩🇰", name: "Denmark", code: "+45"),
        CountryCode(flag: "🇫🇮", name: "Finland", code: "+358"),
        CountryCode(flag: "🇮🇪", name: "Ireland", code: "+353"),
        CountryCode(flag: "🇵🇹", name: "Portugal", code: "+351"),
        CountryCode(flag: "🇬🇷", name: "Greece", code: "+30"),
        CountryCode(flag: "🇵🇱", name: "Poland", code: "+48"),
        CountryCode(flag: "🇹🇷", name: "Turkey", code: "+90"),
        CountryCode(flag: "🇮🇱", name: "Israel", code: "+972"),
        CountryCode(flag: "🇦🇪", name: "UAE", code: "+971"),
        CountryCode(flag: "🇸🇦", name: "Saudi Arabia", code: "+966"),
        CountryCode(flag: "🇿🇦", name: "South Africa", code: "+27"),
        CountryCode(flag: "🇳🇬", name: "Nigeria", code: "+234"),
        CountryCode(flag: "🇪🇬", name: "Egypt", code: "+20"),
        CountryCode(flag: "🇦🇷", name: "Argentina", code: "+54"),
        CountryCode(flag: "🇨🇱", name: "Chile", code: "+56"),
        CountryCode(flag: "🇨🇴", name: "Colombia", code: "+57"),
        CountryCode(flag: "🇵🇪", name: "Peru", code: "+51"),
        CountryCode(flag: "🇻🇪", name: "Venezuela", code: "+58"),
        CountryCode(flag: "🇵🇭", name: "Philippines", code: "+63"),
        CountryCode(flag: "🇻🇳", name: "Vietnam", code: "+84"),
        CountryCode(flag: "🇹🇭", name: "Thailand", code: "+66"),
        CountryCode(flag: "🇲🇾", name: "Malaysia", code: "+60"),
        CountryCode(flag: "🇸🇬", name: "Singapore", code: "+65"),
        CountryCode(flag: "🇮🇩", name: "Indonesia", code: "+62"),
        CountryCode(flag: "🇭🇰", name: "Hong Kong", code: "+852"),
        CountryCode(flag: "🇹🇼", name: "Taiwan", code: "+886"),
        CountryCode(flag: "🇳🇿", name: "New Zealand", code: "+64"),
        CountryCode(flag: "🇵🇰", name: "Pakistan", code: "+92"),
        CountryCode(flag: "🇧🇩", name: "Bangladesh", code: "+880"),
    ]
    
    static let defaultCountry = allCountries.first { $0.name == "United States" }!
}

// MARK: - SMS Verification View
struct SMSVerificationView: View {
    @EnvironmentObject var userAuth: UserAuthManager
    @State private var phoneNumber = ""
    @State private var selectedCountry = CountryCode.defaultCountry
    @State private var verificationCode = ""
    @State private var currentStep: VerificationStep = .phoneEntry
    
    enum VerificationStep {
        case phoneEntry
        case codeVerification
    }
    
    var fullPhoneNumber: String {
        let digits = phoneNumber.filter { $0.isNumber }
        return "\(selectedCountry.code)\(digits)"
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: AppTheme.Spacing.xl) {
                Spacer()
                
                // Header
                VerificationHeader(step: currentStep, phoneNumber: fullPhoneNumber)
                
                // Form Content
                VStack(spacing: AppTheme.Spacing.lg) {
                    switch currentStep {
                    case .phoneEntry:
                        PhoneEntryForm(
                            phoneNumber: $phoneNumber,
                            selectedCountry: $selectedCountry,
                            isLoading: userAuth.isLoading
                        ) {
                            await sendCode()
                        }
                        
                    case .codeVerification:
                        CodeVerificationForm(
                            code: $verificationCode,
                            isLoading: userAuth.isLoading,
                            onVerify: {
                                await verifyCode()
                            },
                            onResend: {
                                await sendCode()
                            },
                            onBack: {
                                currentStep = .phoneEntry
                                verificationCode = ""
                            }
                        )
                    }
                }
                .padding(.horizontal)
                
                // Error Message
                if let error = userAuth.lastError {
                    ErrorBanner(message: error)
                        .padding(.horizontal)
                }
                
                Spacer()
                
                // Footer
                VerificationFooter()
            }
            .padding()
            .navigationBarHidden(true)
            .onTapGesture {
                hideKeyboard()
            }
        }
    }
    
    private func sendCode() async {
        let success = await userAuth.sendVerificationCode(to: fullPhoneNumber)
        if success {
            currentStep = .codeVerification
        }
    }
    
    private func verifyCode() async {
        _ = await userAuth.verifyCode(verificationCode)
        // Auth state listener handles navigation on success
    }
}

// MARK: - Verification Header
struct VerificationHeader: View {
    let step: SMSVerificationView.VerificationStep
    let phoneNumber: String
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: step == .phoneEntry ? "phone.circle.fill" : "message.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(AppTheme.primaryPurple)
            
            Text(step == .phoneEntry ? "Enter Your Phone Number" : "Verify Your Phone")
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text(step == .phoneEntry
                 ? "We'll send a verification code to confirm your identity"
                 : "Enter the 6-digit code sent to \(formatPhoneDisplay(phoneNumber))")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }
    
    private func formatPhoneDisplay(_ phone: String) -> String {
        let digits = phone.filter { $0.isNumber }
        guard digits.count >= 4 else { return phone }
        
        let lastFour = String(digits.suffix(4))
        return "***-***-\(lastFour)"
    }
}

// MARK: - Phone Entry Form
struct PhoneEntryForm: View {
    @Binding var phoneNumber: String
    @Binding var selectedCountry: CountryCode
    let isLoading: Bool
    let onSubmit: () async -> Void
    
    @State private var showingCountryPicker = false
    
    private var isValid: Bool {
        let cleaned = phoneNumber.filter { $0.isNumber }
        return cleaned.count >= 10
    }
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            // Phone Input Row
            HStack(spacing: AppTheme.Spacing.sm) {
                // Country Code Button
                Button(action: { showingCountryPicker = true }) {
                    HStack(spacing: 4) {
                        Text(selectedCountry.flag)
                            .font(.title2)
                        Text(selectedCountry.code)
                            .font(.body)
                            .fontWeight(.medium)
                        Image(systemName: "chevron.down")
                            .font(.caption)
                    }
                    .foregroundColor(.primary)
                    .padding(.horizontal, AppTheme.Spacing.sm)
                    .padding(.vertical, AppTheme.Spacing.sm)
                    .background(Color(.systemGray6))
                    .cornerRadius(AppTheme.Radius.sm)
                }
                
                // Phone Number Field
                TextField("Phone Number", text: $phoneNumber)
                    .keyboardType(.phonePad)
                    .font(.title3)
                    .padding(.horizontal, AppTheme.Spacing.sm)
                    .padding(.vertical, AppTheme.Spacing.sm)
                    .background(Color(.systemGray6))
                    .cornerRadius(AppTheme.Radius.sm)
                    .onChange(of: phoneNumber) { newValue in
                        phoneNumber = formatLocalNumber(newValue)
                    }
            }
            
            Text("Enter your phone number without country code")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Button(action: {
                Task { await onSubmit() }
            }) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "arrow.right.circle.fill")
                    }
                    Text(isLoading ? "Sending..." : "Send Verification Code")
                }
                .appPrimaryButton(isDisabled: !isValid || isLoading)
            }
            .disabled(!isValid || isLoading)
        }
        .sheet(isPresented: $showingCountryPicker) {
            CountryCodePicker(selectedCountry: $selectedCountry)
        }
    }
    
    private func formatLocalNumber(_ input: String) -> String {
        let digits = input.filter { $0.isNumber }
        
        guard !digits.isEmpty else { return "" }
        
        // Format as (XXX) XXX-XXXX for US-style numbers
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
}

// MARK: - Country Code Picker
struct CountryCodePicker: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCountry: CountryCode
    @State private var searchText = ""
    
    private var filteredCountries: [CountryCode] {
        if searchText.isEmpty {
            return CountryCode.allCountries
        }
        return CountryCode.allCountries.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.code.contains(searchText)
        }
    }
    
    var body: some View {
        NavigationView {
            List {
                ForEach(filteredCountries) { country in
                    Button(action: {
                        selectedCountry = country
                        dismiss()
                    }) {
                        HStack {
                            Text(country.flag)
                                .font(.title2)
                            Text(country.name)
                                .foregroundColor(.primary)
                            Spacer()
                            Text(country.code)
                                .foregroundColor(.secondary)
                            
                            if country.id == selectedCountry.id {
                                Image(systemName: "checkmark")
                                    .foregroundColor(AppTheme.primaryPurple)
                            }
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search countries")
            .navigationTitle("Select Country")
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
}

// MARK: - Code Verification Form
struct CodeVerificationForm: View {
    @Binding var code: String
    let isLoading: Bool
    let onVerify: () async -> Void
    let onResend: () async -> Void
    let onBack: () -> Void
    
    @State private var isResending = false
    @FocusState private var isCodeFieldFocused: Bool
    
    private var isValid: Bool {
        code.count == 6 && code.allSatisfy { $0.isNumber }
    }
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            // Code Input
            HStack(spacing: AppTheme.Spacing.sm) {
                ForEach(0..<6, id: \.self) { index in
                    CodeDigitBox(
                        digit: index < code.count ? String(code[code.index(code.startIndex, offsetBy: index)]) : "",
                        isActive: index == code.count && isCodeFieldFocused
                    )
                }
            }
            .onTapGesture {
                isCodeFieldFocused = true
            }
            
            // Hidden text field for input
            TextField("", text: $code)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($isCodeFieldFocused)
                .opacity(0)
                .frame(width: 0, height: 0)
                .onChange(of: code) { newValue in
                    // Limit to 6 digits
                    if newValue.count > 6 {
                        code = String(newValue.prefix(6))
                    }
                    // Filter non-digits
                    code = code.filter { $0.isNumber }
                }
            
            Text("Enter the 6-digit code sent to your phone")
                .font(.caption)
                .foregroundColor(.secondary)
            
            // Verify Button
            Button(action: {
                Task { await onVerify() }
            }) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "checkmark.circle.fill")
                    }
                    Text(isLoading ? "Verifying..." : "Verify & Continue")
                }
                .appPrimaryButton(isDisabled: !isValid || isLoading)
            }
            .disabled(!isValid || isLoading)
            
            // Resend and Back Buttons
            HStack(spacing: AppTheme.Spacing.lg) {
                Button(action: onBack) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                    .font(.subheadline)
                    .foregroundColor(AppTheme.primaryPurple)
                }
                .disabled(isLoading || isResending)
                
                Button(action: {
                    isResending = true
                    Task {
                        await onResend()
                        isResending = false
                    }
                }) {
                    HStack {
                        if isResending {
                            ProgressView()
                                .scaleEffect(0.7)
                        }
                        Text(isResending ? "Sending..." : "Resend Code")
                    }
                    .font(.subheadline)
                    .foregroundColor(AppTheme.primaryPurple)
                }
                .disabled(isLoading || isResending)
            }
        }
        .onAppear {
            isCodeFieldFocused = true
        }
    }
}

// MARK: - Code Digit Box
struct CodeDigitBox: View {
    let digit: String
    let isActive: Bool
    
    var body: some View {
        Text(digit)
            .font(.title)
            .fontWeight(.bold)
            .frame(width: 45, height: 55)
            .background(Color(.systemGray6))
            .cornerRadius(AppTheme.Radius.sm)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.sm)
                    .stroke(isActive ? AppTheme.primaryPurple : Color(.systemGray4), lineWidth: isActive ? 2 : 1)
            )
    }
}

// MARK: - Error Banner
struct ErrorBanner: View {
    let message: String
    
    var body: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(AppTheme.emergencyRed)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(AppTheme.emergencyRed)
            
            Spacer()
        }
        .padding()
        .background(AppTheme.emergencyRed.opacity(0.1))
        .cornerRadius(AppTheme.Radius.sm)
    }
}

// MARK: - Verification Footer
struct VerificationFooter: View {
    var body: some View {
        VStack(spacing: AppTheme.Spacing.xs) {
            Text("By continuing, you agree to our Terms of Service")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("and Privacy Policy")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Preview
struct SMSVerificationView_Previews: PreviewProvider {
    static var previews: some View {
        SMSVerificationView()
            .environmentObject(UserAuthManager.shared)
    }
}
