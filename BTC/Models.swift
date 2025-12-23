//
//  Models.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//  Optimized for cleaner code and better organization
//

import Foundation
import SwiftUI

// MARK: - Protocols
protocol DisplayNameProvider {
    var displayName: String { get }
}

protocol ColorProvider {
    var color: Color { get }
}

// MARK: - User Model
struct User: Codable, Identifiable, Hashable {
    let id: UUID
    let phoneNumber: String
    let isAdmin: Bool
    let isVerified: Bool
    let dateCreated: Date
    let lastLogin: Date
    
    init(id: UUID = UUID(), phoneNumber: String, isAdmin: Bool = false, isVerified: Bool = false, dateCreated: Date = Date(), lastLogin: Date = Date()) {
        self.id = id
        self.phoneNumber = phoneNumber
        self.isAdmin = isAdmin
        self.isVerified = isVerified
        self.dateCreated = dateCreated
        self.lastLogin = lastLogin
    }
    
    var displayName: String {
        let lastFour = String(phoneNumber.suffix(4))
        return isAdmin ? "Admin (\(lastFour))" : "User (\(lastFour))"
    }
    
    var formattedPhoneNumber: String {
        // Format: +1 (234) 567-8901
        let digits = phoneNumber.filter { $0.isNumber }
        guard digits.count >= 10 else { return phoneNumber }
        
        let areaCode = String(digits.suffix(10).prefix(3))
        let prefix = String(digits.suffix(7).prefix(3))
        let line = String(digits.suffix(4))
        let countryCode = digits.count > 10 ? "+\(String(digits.prefix(digits.count - 10))) " : "+1 "
        
        return "\(countryCode)(\(areaCode)) \(prefix)-\(line)"
    }
}

// MARK: - Post Model
struct Post: Identifiable, Codable, Equatable {
    let id: Int
    var title: String
    var category: PostCategory
    var content: String
    var date: String
    var timestamp: TimeInterval
    var lastEdited: String?
    var authorId: String?
    
    init(id: Int = Int(Date().timeIntervalSince1970 * 1000),
         title: String,
         category: PostCategory,
         content: String,
         authorId: String? = nil) {
        self.id = id
        self.title = title
        self.category = category
        self.content = content
        self.timestamp = Date().timeIntervalSince1970
        self.date = DateFormatter.appDateFormatter.string(from: Date())
        self.authorId = authorId
    }
    
    // Compare all fields so SwiftUI detects content changes
    static func == (lhs: Post, rhs: Post) -> Bool {
        lhs.id == rhs.id &&
        lhs.title == rhs.title &&
        lhs.category == rhs.category &&
        lhs.content == rhs.content &&
        lhs.lastEdited == rhs.lastEdited
    }
}

enum PostCategory: String, CaseIterable, Codable, DisplayNameProvider, ColorProvider {
    case announcement
    case update
    case request
    case event
    
    var displayName: String {
        switch self {
        case .announcement: return "Announcement"
        case .update: return "Update"
        case .request: return "Request"
        case .event: return "Event"
        }
    }
    
    var color: Color {
        switch self {
        case .announcement: return AppTheme.announcementGreen
        case .update: return AppTheme.updateBlue
        case .request: return AppTheme.requestYellow
        case .event: return AppTheme.eventRed
        }
    }
    
    var icon: String {
        switch self {
        case .announcement: return "megaphone.fill"
        case .update: return "arrow.triangle.2.circlepath"
        case .request: return "hand.raised.fill"
        case .event: return "calendar"
        }
    }
}

// MARK: - Maintenance Request Model
struct MaintenanceRequest: Identifiable, Codable, Equatable {
    let id: Int
    var name: String
    var phone: String
    var location: String
    var issueType: IssueType
    var priority: Priority
    var description: String
    var preferredTime: PreferredTime
    var date: String
    var timestamp: TimeInterval
    var status: RequestStatus
    var notes: String?
    var assignedTo: String?
    var completedDate: String?
    
    init(id: Int = Int(Date().timeIntervalSince1970 * 1000),
         name: String,
         phone: String,
         location: String,
         issueType: IssueType,
         priority: Priority,
         description: String,
         preferredTime: PreferredTime,
         status: RequestStatus = .pending) {
        self.id = id
        self.name = name
        self.phone = phone
        self.location = location
        self.issueType = issueType
        self.priority = priority
        self.description = description
        self.preferredTime = preferredTime
        self.timestamp = Date().timeIntervalSince1970
        self.date = DateFormatter.appDateFormatter.string(from: Date())
        self.status = status
    }
    
    // Compare key fields so SwiftUI detects status/note changes
    static func == (lhs: MaintenanceRequest, rhs: MaintenanceRequest) -> Bool {
        lhs.id == rhs.id &&
        lhs.status == rhs.status &&
        lhs.notes == rhs.notes &&
        lhs.assignedTo == rhs.assignedTo &&
        lhs.completedDate == rhs.completedDate
    }
}

enum IssueType: String, CaseIterable, Codable, DisplayNameProvider, ColorProvider {
    case plumbing
    case electrical
    case hvac
    case appliance
    case structural
    case pest
    case landscaping
    case other
    
    var displayName: String {
        switch self {
        case .plumbing: return "Plumbing"
        case .electrical: return "Electrical"
        case .hvac: return "HVAC"
        case .appliance: return "Appliance"
        case .structural: return "Structural"
        case .pest: return "Pest Control"
        case .landscaping: return "Landscaping"
        case .other: return "Other"
        }
    }
    
    var color: Color {
        switch self {
        case .plumbing: return .blue
        case .electrical: return .yellow
        case .hvac: return .cyan
        case .appliance: return .purple
        case .structural: return .brown
        case .pest: return .orange
        case .landscaping: return .green
        case .other: return .gray
        }
    }
    
    var icon: String {
        switch self {
        case .plumbing: return "drop.fill"
        case .electrical: return "bolt.fill"
        case .hvac: return "thermometer"
        case .appliance: return "washer.fill"
        case .structural: return "building.2.fill"
        case .pest: return "ant.fill"
        case .landscaping: return "leaf.fill"
        case .other: return "wrench.fill"
        }
    }
}

enum Priority: String, CaseIterable, Codable, DisplayNameProvider, ColorProvider {
    case low
    case medium
    case high
    case emergency
    
    var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        case .emergency: return "Emergency"
        }
    }
    
    var fullDescription: String {
        switch self {
        case .low: return "Low - Non-urgent"
        case .medium: return "Medium - Some urgency"
        case .high: return "High - Urgent"
        case .emergency: return "Emergency - Immediate attention needed"
        }
    }
    
    var color: Color {
        switch self {
        case .low: return AppTheme.lowPriorityGreen
        case .medium: return AppTheme.mediumPriorityYellow
        case .high: return AppTheme.highPriorityOrange
        case .emergency: return AppTheme.emergencyRed
        }
    }
    
    var sortOrder: Int {
        switch self {
        case .emergency: return 0
        case .high: return 1
        case .medium: return 2
        case .low: return 3
        }
    }
}

enum PreferredTime: String, CaseIterable, Codable, DisplayNameProvider {
    case morning
    case afternoon
    case evening
    case anytime
    
    var displayName: String {
        switch self {
        case .morning: return "Morning (9 AM - 12 PM)"
        case .afternoon: return "Afternoon (12 PM - 5 PM)"
        case .evening: return "Evening (5 PM - 8 PM)"
        case .anytime: return "Anytime"
        }
    }
}

enum RequestStatus: String, CaseIterable, Codable, DisplayNameProvider, ColorProvider {
    case pending
    case inProgress
    case completed
    case cancelled
    
    var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .inProgress: return "In Progress"
        case .completed: return "Completed"
        case .cancelled: return "Cancelled"
        }
    }
    
    var color: Color {
        switch self {
        case .pending: return AppTheme.pendingYellow
        case .inProgress: return AppTheme.inProgressBlue
        case .completed: return AppTheme.completedGreen
        case .cancelled: return AppTheme.cancelledRed
        }
    }
    
    var icon: String {
        switch self {
        case .pending: return "clock.fill"
        case .inProgress: return "wrench.and.screwdriver.fill"
        case .completed: return "checkmark.circle.fill"
        case .cancelled: return "xmark.circle.fill"
        }
    }
}

// MARK: - Firebase Extensions
extension Post {
    static func fromFirestore(_ data: [String: Any]) -> Post? {
        guard let id = data["id"] as? Int,
              let title = data["title"] as? String,
              let categoryRaw = data["category"] as? String,
              let category = PostCategory(rawValue: categoryRaw),
              let content = data["content"] as? String,
              let date = data["date"] as? String,
              let timestamp = data["timestamp"] as? TimeInterval else {
            return nil
        }
        
        var post = Post(id: id, title: title, category: category, content: content)
        post.date = date
        post.timestamp = timestamp
        post.lastEdited = data["lastEdited"] as? String
        post.authorId = data["authorId"] as? String
        
        return post
    }
    
    func toFirestore() -> [String: Any] {
        var data: [String: Any] = [
            "id": id,
            "title": title,
            "category": category.rawValue,
            "content": content,
            "date": date,
            "timestamp": timestamp
        ]
        
        if let lastEdited = lastEdited {
            data["lastEdited"] = lastEdited
        }
        if let authorId = authorId {
            data["authorId"] = authorId
        }
        
        return data
    }
}

extension MaintenanceRequest {
    static func fromFirestore(_ data: [String: Any]) -> MaintenanceRequest? {
        guard let id = data["id"] as? Int,
              let name = data["name"] as? String,
              let phone = data["phone"] as? String,
              let location = data["location"] as? String,
              let issueTypeRaw = data["issueType"] as? String,
              let issueType = IssueType(rawValue: issueTypeRaw),
              let priorityRaw = data["priority"] as? String,
              let priority = Priority(rawValue: priorityRaw),
              let description = data["description"] as? String,
              let preferredTimeRaw = data["preferredTime"] as? String,
              let preferredTime = PreferredTime(rawValue: preferredTimeRaw),
              let date = data["date"] as? String,
              let timestamp = data["timestamp"] as? TimeInterval,
              let statusRaw = data["status"] as? String,
              let status = RequestStatus(rawValue: statusRaw) else {
            return nil
        }
        
        var request = MaintenanceRequest(
            id: id,
            name: name,
            phone: phone,
            location: location,
            issueType: issueType,
            priority: priority,
            description: description,
            preferredTime: preferredTime,
            status: status
        )
        request.date = date
        request.timestamp = timestamp
        request.notes = data["notes"] as? String
        request.assignedTo = data["assignedTo"] as? String
        request.completedDate = data["completedDate"] as? String
        
        return request
    }
    
    func toFirestore() -> [String: Any] {
        var data: [String: Any] = [
            "id": id,
            "name": name,
            "phone": phone,
            "location": location,
            "issueType": issueType.rawValue,
            "priority": priority.rawValue,
            "description": description,
            "preferredTime": preferredTime.rawValue,
            "date": date,
            "timestamp": timestamp,
            "status": status.rawValue
        ]
        
        if let notes = notes {
            data["notes"] = notes
        }
        if let assignedTo = assignedTo {
            data["assignedTo"] = assignedTo
        }
        if let completedDate = completedDate {
            data["completedDate"] = completedDate
        }
        
        return data
    }
}

extension User {
    static func fromFirestore(_ data: [String: Any]) -> User? {
        guard let idString = data["id"] as? String,
              let id = UUID(uuidString: idString),
              let phoneNumber = data["phoneNumber"] as? String else {
            return nil
        }
        
        return User(
            id: id,
            phoneNumber: phoneNumber,
            isAdmin: data["isAdmin"] as? Bool ?? false,
            isVerified: data["isVerified"] as? Bool ?? false,
            dateCreated: (data["dateCreated"] as? TimeInterval).map { Date(timeIntervalSince1970: $0) } ?? Date(),
            lastLogin: (data["lastLogin"] as? TimeInterval).map { Date(timeIntervalSince1970: $0) } ?? Date()
        )
    }
    
    func toFirestore() -> [String: Any] {
        return [
            "id": id.uuidString,
            "phoneNumber": phoneNumber,
            "isAdmin": isAdmin,
            "isVerified": isVerified,
            "dateCreated": dateCreated.timeIntervalSince1970,
            "lastLogin": lastLogin.timeIntervalSince1970
        ]
    }
}

// MARK: - Date Formatter Extension
extension DateFormatter {
    static let appDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .short
        return formatter
    }()
    
    static let shortDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }()
    
    static let isoFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        return formatter
    }()
}

// MARK: - Result Types for Error Handling
enum AppError: Error, LocalizedError {
    case networkError(String)
    case authenticationError(String)
    case validationError(String)
    case firebaseError(String)
    case unknownError
    
    var errorDescription: String? {
        switch self {
        case .networkError(let message): return "Network Error: \(message)"
        case .authenticationError(let message): return "Authentication Error: \(message)"
        case .validationError(let message): return "Validation Error: \(message)"
        case .firebaseError(let message): return "Database Error: \(message)"
        case .unknownError: return "An unknown error occurred"
        }
    }
}
