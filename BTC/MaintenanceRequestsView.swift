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
    @State private var searchText = ""
    @State private var selectedStatus: RequestStatus? = nil
    
    var allRequests: [MaintenanceRequest] {
        dataManager.maintenanceRequests.sorted { $0.timestamp < $1.timestamp }
    }
    
    var filteredRequests: [MaintenanceRequest] {
        let statusFiltered = selectedStatus == nil ? allRequests : allRequests.filter { $0.status == selectedStatus }
        
        if searchText.isEmpty {
            return statusFiltered
        } else {
            return statusFiltered.filter { 
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.location.localizedCaseInsensitiveContains(searchText) ||
                $0.issueType.displayName.localizedCaseInsensitiveContains(searchText)
            }
        }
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
                
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("Search requests...", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)
                .padding(.bottom, 8)
                .background(Color(.systemBackground))
                
                // Status Filter Tabs
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        // All Status Button
                        Button(action: {
                            selectedStatus = nil
                        }) {
                            Text("All")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(selectedStatus == nil ? .white : AppTheme.primaryPurple)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(selectedStatus == nil ? AppTheme.primaryPurple : Color.clear)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(AppTheme.primaryPurple, lineWidth: 1)
                                )
                                .cornerRadius(20)
                        }
                        
                        // Individual Status Buttons
                        ForEach(RequestStatus.allCases, id: \.self) { status in
                            Button(action: {
                                selectedStatus = status
                            }) {
                                Text(status.displayName)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(selectedStatus == status ? .white : statusColor(status))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedStatus == status ? statusColor(status) : Color.clear)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(statusColor(status), lineWidth: 1)
                                    )
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 8)
                .background(Color(.systemBackground))
                
                // Requests List
                if filteredRequests.isEmpty {
                    EmptyMaintenanceRequestsView()
                } else {
                    List(filteredRequests) { request in
                        MaintenanceRequestRowView(request: request, selectedRequest: $selectedRequest)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                        .listRowBackground(Color.clear)
                    }
                    .listStyle(PlainListStyle())
                    .background(Color(.systemGroupedBackground))
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(item: $selectedRequest) { request in
            MaintenanceRequestDetailView(request: request)
                .environmentObject(dataManager)
        }
    }
    
    private func statusColor(_ status: RequestStatus) -> Color {
        switch status {
        case .pending: return .orange
        case .inProgress: return .blue
        case .completed: return .green
        case .cancelled: return .red
        }
    }
}

struct MaintenanceRequestRowView: View {
    let request: MaintenanceRequest
    @Binding var selectedRequest: MaintenanceRequest?
    
    var body: some View {
        Button(action: {
            selectedRequest = request
        }) {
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
        case .pending: return .yellow
        case .inProgress: return .blue
        case .completed: return .green
        case .cancelled: return .red
        }
    }
    
    private var priorityColor: Color {
        switch request.priority {
        case .low: return .green
        case .medium: return .yellow
        case .high: return .orange
        case .emergency: return .red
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
    @State private var showingSuccessAlert = false
    
    init(request: MaintenanceRequest) {
        self.request = request
        self._selectedStatus = State(initialValue: request.status)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Maintenance Request")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button("Done") {
                    dismiss()
                }
                .foregroundColor(AppTheme.primaryPurple)
            }
            .padding()
            .background(Color(.systemBackground))
            
            ScrollView {
                VStack(spacing: 16) {
                    // Request Info
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Request #\(request.id)")
                                .font(.headline)
                                .fontWeight(.bold)
                            Spacer()
                            StatusBadge(status: request.status)
                        }
                        Text("Submitted: \(request.date)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(8)
                    
                    // Contact Info
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Contact Information")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(spacing: 4) {
                            HStack {
                                Text("Name:").fontWeight(.medium)
                                Spacer()
                                Text(request.name)
                            }
                            HStack {
                                Text("Phone:").fontWeight(.medium)
                                Spacer()
                                Text(request.phone)
                            }
                            HStack {
                                Text("Unit:").fontWeight(.medium)
                                Spacer()
                                Text(request.location)
                            }
                        }
                        .font(.subheadline)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(8)
                    
                    // Issue Details
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Issue Details")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(spacing: 4) {
                            HStack {
                                Text("Type:").fontWeight(.medium)
                                Spacer()
                                Text(request.issueType.displayName)
                            }
                            HStack {
                                Text("Priority:").fontWeight(.medium)
                                Spacer()
                                Text(request.priority.displayName)
                            }
                            HStack {
                                Text("Preferred Time:").fontWeight(.medium)
                                Spacer()
                                Text(request.preferredTime.displayName)
                            }
                        }
                        .font(.subheadline)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(8)
                    
                    // Description
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text(request.description)
                            .font(.body)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(8)
                    
                    // Status Management
                    if dataManager.isAdminLoggedIn {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Status Management")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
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
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(8)
                    }
                }
                .padding()
            }
        }
        .background(Color(.systemGroupedBackground))
        .alert("Status Updated", isPresented: $showingSuccessAlert) {
            Button("OK") { }
        } message: {
            Text("Request status has been updated successfully!")
        }
    }
    
    private func updateRequestStatus() {
        var updatedRequest = request
        updatedRequest.status = selectedStatus
        dataManager.updateMaintenanceRequest(updatedRequest)
        
        // Show success alert
        showingSuccessAlert = true
        
        // Auto-close if status changed to completed
        if selectedStatus == .completed {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                dismiss()
            }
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
        case .pending: return .yellow
        case .inProgress: return .blue
        case .completed: return .green
        case .cancelled: return .red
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
