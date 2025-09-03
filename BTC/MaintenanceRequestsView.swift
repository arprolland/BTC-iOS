//
//  MaintenanceRequestsView.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//

import SwiftUI

struct MaintenanceRequestsView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedRequest: MaintenanceRequest?
    @State private var showingDetailView = false
    
    var sortedRequests: [MaintenanceRequest] {
        dataManager.maintenanceRequests.sorted { $0.timestamp < $1.timestamp }
    }
    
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
                    
                    Text("View and manage all maintenance requests")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.systemBackground))
                
                // Requests List
                if sortedRequests.isEmpty {
                    EmptyMaintenanceRequestsView()
                } else {
                    List(sortedRequests) { request in
                        MaintenanceRequestRowView(request: request) {
                            selectedRequest = request
                            showingDetailView = true
                        }
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                        .listRowBackground(Color.clear)
                    }
                    .listStyle(PlainListStyle())
                    .background(Color(.systemGroupedBackground))
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingDetailView) {
            if let request = selectedRequest {
                MaintenanceRequestDetailView(request: request)
            }
        }
    }
}

struct MaintenanceRequestRowView: View {
    let request: MaintenanceRequest
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Status indicator
                Circle()
                    .fill(statusColor)
                    .frame(width: 12, height: 12)
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(request.name)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Text(request.issueType.displayName)
                            .font(.caption)
                            .fontWeight(.medium)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(issueTypeColor.opacity(0.2))
                            .foregroundColor(issueTypeColor)
                            .cornerRadius(8)
                    }
                    
                    HStack {
                        Text("Unit #\(request.location)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text(request.date)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Priority: \(request.priority.displayName)")
                            .font(.caption)
                            .foregroundColor(priorityColor)
                        
                        Spacer()
                        
                        Text("Status: \(request.status.displayName)")
                            .font(.caption)
                            .foregroundColor(statusColor)
                    }
                }
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var statusColor: Color {
        switch request.status {
        case .pending: return AppTheme.pendingYellow
        case .inProgress: return AppTheme.inProgressBlue
        case .completed: return AppTheme.completedGreen
        case .cancelled: return AppTheme.cancelledRed
        }
    }
    
    private var priorityColor: Color {
        switch request.priority {
        case .low: return AppTheme.lowPriorityGreen
        case .medium: return AppTheme.mediumPriorityYellow
        case .high: return AppTheme.highPriorityOrange
        case .emergency: return AppTheme.emergencyRed
        }
    }
    
    private var issueTypeColor: Color {
        switch request.issueType {
        case .plumbing: return .blue
        case .electrical: return .yellow
        case .hvac: return .orange
        case .appliance: return .purple
        case .structural: return .red
        case .other: return .gray
        }
    }
}

struct MaintenanceRequestDetailView: View {
    let request: MaintenanceRequest
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedStatus: RequestStatus
    
    init(request: MaintenanceRequest) {
        self.request = request
        self._selectedStatus = State(initialValue: request.status)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Request #\(request.id)")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Spacer()
                            
                            StatusBadge(status: request.status)
                        }
                        
                        Text("Submitted: \(request.date)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                    
                    // Contact Information
                    DetailSection(title: "Contact Information") {
                        VStack(spacing: 12) {
                            DetailRow(label: "Name", value: request.name)
                            DetailRow(label: "Phone", value: request.phone)
                            DetailRow(label: "Unit Number", value: request.location)
                        }
                    }
                    
                    // Issue Details
                    DetailSection(title: "Issue Details") {
                        VStack(spacing: 12) {
                            DetailRow(label: "Issue Type", value: request.issueType.displayName)
                            DetailRow(label: "Priority", value: request.priority.displayName)
                            DetailRow(label: "Preferred Contact Time", value: request.preferredTime.displayName)
                        }
                    }
                    
                    // Description
                    DetailSection(title: "Description") {
                        Text(request.description)
                            .font(.body)
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    // Status Management (Admin Only)
                    if dataManager.isAdminLoggedIn {
                        DetailSection(title: "Status Management") {
                            VStack(spacing: 12) {
                                Picker("Status", selection: $selectedStatus) {
                                    ForEach(RequestStatus.allCases, id: \.self) { status in
                                        Text(status.displayName).tag(status)
                                    }
                                }
                                .pickerStyle(SegmentedPickerStyle())
                                
                                Button("Update Status") {
                                    updateRequestStatus()
                                }
                                .appButtonStyle(color: AppTheme.primaryPurple)
                                .disabled(selectedStatus == request.status)
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Maintenance Request")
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
    
    private func updateRequestStatus() {
        var updatedRequest = request
        updatedRequest.status = selectedStatus
        dataManager.updateMaintenanceRequest(updatedRequest)
    }
}

struct DetailSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            content
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
                .frame(width: 120, alignment: .leading)
            
            Text(value)
                .font(.subheadline)
                .foregroundColor(.primary)
            
            Spacer()
        }
    }
}

struct StatusBadge: View {
    let status: RequestStatus
    
    var body: some View {
        Text(status.displayName)
            .font(.caption)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor.opacity(0.2))
            .foregroundColor(statusColor)
            .cornerRadius(8)
    }
    
    private var statusColor: Color {
        switch status {
        case .pending: return AppTheme.pendingYellow
        case .inProgress: return AppTheme.inProgressBlue
        case .completed: return AppTheme.completedGreen
        case .cancelled: return AppTheme.cancelledRed
        }
    }
}

struct EmptyMaintenanceRequestsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "wrench.and.screwdriver")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No Maintenance Requests")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("Maintenance requests will appear here when residents submit them.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

struct MaintenanceRequestsView_Previews: PreviewProvider {
    static var previews: some View {
        MaintenanceRequestsView()
            .environmentObject(DataManager.shared)
    }
}
