//
//  AdminConfig.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import Foundation

// MARK: - Admin Configuration
struct AdminConfig {
    // List of phone numbers that have admin access
    // Add/remove phone numbers here to manage admin access
    static let adminPhoneNumbers: Set<String> = [
        "+1234567890",  // John Smith
        "+1234567891",  // Sarah Johnson
        "+15551234567", // Another admin
        "+15559876543"  // Another admin
    ]
    
    // Check if a phone number has admin access
    static func isAdminPhoneNumber(_ phoneNumber: String) -> Bool {
        return adminPhoneNumbers.contains(phoneNumber)
    }
    
    // Get formatted admin phone numbers for display
    static var formattedAdminNumbers: [String] {
        return Array(adminPhoneNumbers).sorted()
    }
}
