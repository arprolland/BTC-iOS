//
//  SMSVerificationView.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import SwiftUI
import FirebaseAuth

struct SMSVerificationView: View {
    @EnvironmentObject var userAuth: UserAuthManager
    @State private var phoneNumber = ""
    @State private var smsCode = ""
    @State private var isVerifying = false
    @State private var isSendingSMS = false
    @State private var showingError = false
    @State private var errorMessage = ""
    @State private var currentStep: VerificationStep = .phoneEntry
    
    enum VerificationStep {
        case phoneEntry
        case smsVerification
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                Spacer()
                
                // Header
                VStack(spacing: 16) {
                    Image(systemName: currentStep == .phoneEntry ? "phone.circle.fill" : "message.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(AppTheme.primaryPurple)
                    
                    Text(currentStep == .phoneEntry ? "Enter Your Phone Number" : "Verify Your Phone")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                    
                    Text(currentStep == .phoneEntry ? 
                         "We'll send a verification code to confirm your identity" : 
                         "Enter the 6-digit code sent to \(phoneNumber)")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                // Content
                VStack(spacing: 24) {
                    if currentStep == .phoneEntry {
                        phoneEntryView
                    } else {
                        smsVerificationView
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Footer
                VStack(spacing: 8) {
                    Text("Admin phone numbers:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(AdminConfig.formattedAdminNumbers.joined(separator: ", "))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal)
            }
            .padding()
            .navigationBarHidden(true)
        }
        .alert("Error", isPresented: $showingError) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Phone Entry View
    private var phoneEntryView: some View {
        VStack(spacing: 16) {
            TextField("Phone Number", text: $phoneNumber)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.phonePad)
                .font(.title2)
                .multilineTextAlignment(.center)
                .onChange(of: phoneNumber) { newValue in
                    // Format phone number as user types
                    phoneNumber = formatPhoneNumber(newValue)
                }
            
            Text("Format: +1234567890")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Button(action: sendSMS) {
                HStack {
                    if isSendingSMS {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "arrow.right.circle.fill")
                    }
                    Text(isSendingSMS ? "Sending..." : "Send Verification Code")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isValidPhoneNumber(phoneNumber) ? AppTheme.primaryPurple : Color.gray)
                .cornerRadius(12)
            }
            .disabled(!isValidPhoneNumber(phoneNumber) || isSendingSMS)
        }
    }
    
    // MARK: - SMS Verification View
    private var smsVerificationView: some View {
        VStack(spacing: 16) {
            TextField("Enter 6-digit code", text: $smsCode)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.numberPad)
                .multilineTextAlignment(.center)
                .font(.title)
                .onChange(of: smsCode) { newValue in
                    // Limit to 6 digits
                    if newValue.count > 6 {
                        smsCode = String(newValue.prefix(6))
                    }
                }
            
            Text("Enter the 6-digit code sent to your phone")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Button(action: verifyCode) {
                HStack {
                    if isVerifying {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "checkmark.circle.fill")
                    }
                    Text(isVerifying ? "Verifying..." : "Verify & Continue")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(smsCode.count == 6 ? AppTheme.primaryPurple : Color.gray)
                .cornerRadius(12)
            }
            .disabled(smsCode.count != 6 || isVerifying)
            
            // Resend SMS button
            Button(action: resendSMS) {
                Text("Resend SMS")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.primaryPurple)
            }
            .disabled(isSendingSMS)
        }
    }
    
    // MARK: - Actions
    private func sendSMS() {
        guard isValidPhoneNumber(phoneNumber) else { return }
        
        isSendingSMS = true
        
        // Start verification process
        userAuth.startVerification(phoneNumber: phoneNumber)
        
        // Send SMS using the simplified method
        userAuth.sendSMSVerification(to: phoneNumber) { success in
            DispatchQueue.main.async {
                isSendingSMS = false
                if success {
                    currentStep = .smsVerification
                } else {
                    errorMessage = "Failed to send SMS. Please try again."
                    showingError = true
                }
            }
        }
    }
    
    private func verifyCode() {
        guard smsCode.count == 6 else { return }
        
        isVerifying = true
        
        userAuth.verifySMSCode(smsCode) { success in
            DispatchQueue.main.async {
                isVerifying = false
                if success {
                    // Firebase auth state listener will handle the rest
                    // No need to call completeVerification() manually
                } else {
                    errorMessage = "Invalid verification code. Please try again."
                    showingError = true
                }
            }
        }
    }
    
    private func resendSMS() {
        sendSMS()
    }
    
    // MARK: - Helper Functions
    private func isValidPhoneNumber(_ phone: String) -> Bool {
        // Simple validation for phone number format
        let cleaned = phone.replacingOccurrences(of: "[^0-9+]", with: "", options: .regularExpression)
        return cleaned.count >= 10 && cleaned.hasPrefix("+")
    }
    
    private func formatPhoneNumber(_ phone: String) -> String {
        // Remove all non-numeric characters except +
        let cleaned = phone.replacingOccurrences(of: "[^0-9+]", with: "", options: .regularExpression)
        
        // Ensure it starts with +
        if !cleaned.hasPrefix("+") && !cleaned.isEmpty {
            return "+" + cleaned
        }
        
        return cleaned
    }
}


struct SMSVerificationView_Previews: PreviewProvider {
    static var previews: some View {
        SMSVerificationView()
            .environmentObject(UserAuthManager.shared)
    }
}
