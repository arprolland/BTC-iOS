//
//  Models.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import Foundation

protocol DisplayNameProvider {
    var displayName: String { get }
}

// MARK: - Post Model
struct Post: Identifiable, Codable {
    let id: Int
    var title: String
    var category: PostCategory
    var content: String
    var date: String
    var timestamp: TimeInterval
    var lastEdited: String?
    
    init(id: Int = Int(Date().timeIntervalSince1970), title: String, category: PostCategory, content: String) {
        self.id = id
        self.title = title
        self.category = category
        self.content = content
        self.timestamp = Date().timeIntervalSince1970
        self.date = DateFormatter.postDateFormatter.string(from: Date())
    }
}

enum PostCategory: String, CaseIterable, Codable, DisplayNameProvider {
    case announcement = "announcement"
    case update = "update"
    case request = "request"
    case event = "event"
    
    var displayName: String {
        switch self {
        case .announcement: return "Announcement"
        case .update: return "Update"
        case .request: return "Request"
        case .event: return "Event"
        }
    }
    
    var color: String {
        switch self {
        case .announcement: return "green"
        case .update: return "blue"
        case .request: return "yellow"
        case .event: return "red"
        }
    }
}

// MARK: - Maintenance Request Model
struct MaintenanceRequest: Identifiable, Codable {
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
    
    init(id: Int = Int(Date().timeIntervalSince1970), name: String, phone: String, location: String, issueType: IssueType, priority: Priority, description: String, preferredTime: PreferredTime) {
        self.id = id
        self.name = name
        self.phone = phone
        self.location = location
        self.issueType = issueType
        self.priority = priority
        self.description = description
        self.preferredTime = preferredTime
        self.timestamp = Date().timeIntervalSince1970
        self.date = DateFormatter.postDateFormatter.string(from: Date())
        self.status = .pending
    }
}

enum IssueType: String, CaseIterable, Codable, DisplayNameProvider {
    case plumbing = "plumbing"
    case electrical = "electrical"
    case hvac = "hvac"
    case appliance = "appliance"
    case structural = "structural"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .plumbing: return "Plumbing"
        case .electrical: return "Electrical"
        case .hvac: return "HVAC"
        case .appliance: return "Appliance"
        case .structural: return "Structural"
        case .other: return "Other"
        }
    }
}

enum Priority: String, CaseIterable, Codable, DisplayNameProvider {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case emergency = "emergency"
    
    var displayName: String {
        switch self {
        case .low: return "Low - Non-urgent"
        case .medium: return "Medium - Some urgency"
        case .high: return "High - Urgent"
        case .emergency: return "Emergency - Immediate attention needed"
        }
    }
    
    var color: String {
        switch self {
        case .low: return "green"
        case .medium: return "yellow"
        case .high: return "orange"
        case .emergency: return "red"
        }
    }
}

enum PreferredTime: String, CaseIterable, Codable, DisplayNameProvider {
    case morning = "morning"
    case afternoon = "afternoon"
    case anytime = "anytime"
    
    var displayName: String {
        switch self {
        case .morning: return "Morning (9 AM - 12 PM)"
        case .afternoon: return "Afternoon (1 PM - 5 PM)"
        case .anytime: return "Anytime"
        }
    }
}

enum RequestStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case inProgress = "inProgress"
    case completed = "completed"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .inProgress: return "In Progress"
        case .completed: return "Completed"
        case .cancelled: return "Cancelled"
        }
    }
    
    var color: String {
        switch self {
        case .pending: return "yellow"
        case .inProgress: return "blue"
        case .completed: return "green"
        case .cancelled: return "red"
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
        
        return post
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
            preferredTime: preferredTime
        )
        request.date = date
        request.timestamp = timestamp
        request.status = status
        
        return request
    }
}

// MARK: - Date Formatter Extension
extension DateFormatter {
    static let postDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .short
        return formatter
    }()
}
