//
//  MaintenanceRequestsView.swift
//  BTC
//
//  Created by Alex Rolland on 9/2/25.
//  Optimized admin view for managing maintenance requests
//

import SwiftUI

struct MaintenanceRequestsView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    @State private var selectedRequest: MaintenanceRequest?
    @State private var searchText = ""
    @State private var selectedStatus: RequestStatus?
    @State private var sortBy: SortOption = .newest
    
    enum SortOption: String, CaseIterable {
        case newest = "Newest"
        case oldest = "Oldest"
        case priority = "Priority"
        
        var comparator: (MaintenanceRequest, MaintenanceRequest) -> Bool {
            switch self {
            case .newest:
                return { $0.timestamp > $1.timestamp }
            case .oldest:
                return { $0.timestamp < $1.timestamp }
            case .priority:
                return { $0.priority.sortOrder < $1.priority.sortOrder }
            }
        }
    }
    
    private var filteredRequests: [MaintenanceRequest] {
        var requests = dataManager.maintenanceRequests
        
        // Filter by status
        if let status = selectedStatus {
            requests = requests.filter { $0.status == status }
        }
        
        // Filter by search
        if !searchText.isEmpty {
            requests = requests.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.location.localizedCaseInsensitiveContains(searchText) ||
                $0.issueType.displayName.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Sort
        return requests.sorted(by: sortBy.comparator)
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: AppTheme.Spacing.sm) {
                    // Search Bar
                    SearchBar(text: $searchText, placeholder: "Search requests...")
                        .padding(.horizontal)
                    
                    // Filter Tabs
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: AppTheme.Spacing.sm) {
                            StatusFilterButton(
                                title: "All",
                                count: dataManager.maintenanceRequests.count,
                                isSelected: selectedStatus == nil,
                                color: AppTheme.primaryPurple
                            ) {
                                selectedStatus = nil
                            }
                            
                            ForEach(RequestStatus.allCases, id: \.self) { status in
                                StatusFilterButton(
                                    title: status.displayName,
                                    count: dataManager.requestsByStatus(status).count,
                                    isSelected: selectedStatus == status,
                                    color: status.color
                                ) {
                                    selectedStatus = status
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Sort Options
                    HStack {
                        Text("\(filteredRequests.count) requests")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Menu {
                            ForEach(SortOption.allCases, id: \.self) { option in
                                Button(action: { sortBy = option }) {
                                    HStack {
                                        Text(option.rawValue)
                                        if sortBy == option {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: AppTheme.Spacing.xxs) {
                                Text("Sort: \(sortBy.rawValue)")
                                Image(systemName: "arrow.up.arrow.down")
                            }
                            .font(.caption)
                            .foregroundColor(AppTheme.primaryPurple)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, AppTheme.Spacing.sm)
                .background(Color(.systemBackground))
                
                // Requests List
                if filteredRequests.isEmpty {
                    EmptyStateView(
                        icon: "wrench.and.screwdriver",
                        title: "No Requests Found",
                        message: selectedStatus != nil 
                            ? "No \(selectedStatus!.displayName.lowercased()) requests" 
                            : "No maintenance requests match your search"
                    )
                } else {
                    List(filteredRequests) { request in
                        RequestRowView(request: request)
                            .onTapGesture {
                                selectedRequest = request
                            }
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                            .listRowBackground(Color.clear)
                    }
                    .listStyle(PlainListStyle())
                    .background(Color(.systemGroupedBackground))
                }
            }
            .navigationTitle("Maintenance Requests")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .sheet(item: $selectedRequest) { request in
                RequestDetailView(request: request)
            }
        }
    }
}

// MARK: - Status Filter Button
struct StatusFilterButton: View {
    let title: String
    let count: Int
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: AppTheme.Spacing.xxs) {
                Text(title)
                Text("(\(count))")
                    .font(.caption2)
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(isSelected ? .white : color)
            .padding(.horizontal, AppTheme.Spacing.md)
            .padding(.vertical, AppTheme.Spacing.xs)
            .background(isSelected ? color : Color.clear)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.xl)
                    .stroke(color, lineWidth: 1)
            )
            .cornerRadius(AppTheme.Radius.xl)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Request Row View
struct RequestRowView: View {
    let request: MaintenanceRequest
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            // Status Indicator
            Circle()
                .fill(request.status.color)
                .frame(width: 12, height: 12)
            
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xxs) {
                HStack {
                    Text(request.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    Text(request.issueType.displayName)
                        .appBadge(color: request.issueType.color, size: .small)
                }
                
                HStack {
                    Text("Unit \(request.location)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(request.date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Label(request.priority.displayName, systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundColor(request.priority.color)
                    
                    Spacer()
                    
                    Text(request.status.displayName)
                        .appBadge(color: request.status.color, size: .small)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(AppTheme.Radius.md)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

// MARK: - Request Detail View
struct RequestDetailView: View {
    let request: MaintenanceRequest
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    @State private var selectedStatus: RequestStatus
    @State private var showingSuccessAlert = false
    
    init(request: MaintenanceRequest) {
        self.request = request
        self._selectedStatus = State(initialValue: request.status)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: AppTheme.Spacing.md) {
                    // Request Info Card
                    DetailCard(title: "Request Information") {
                        DetailRow(label: "Request #", value: "\(request.id)")
                        DetailRow(label: "Status", value: request.status.displayName, valueColor: request.status.color)
                        DetailRow(label: "Submitted", value: request.date)
                    }
                    
                    // Contact Info Card
                    DetailCard(title: "Contact Information") {
                        DetailRow(label: "Name", value: request.name)
                        DetailRow(label: "Phone", value: request.phone, isPhone: true)
                        DetailRow(label: "Unit", value: request.location)
                    }
                    
                    // Issue Details Card
                    DetailCard(title: "Issue Details") {
                        DetailRow(label: "Type", value: request.issueType.displayName)
                        DetailRow(label: "Priority", value: request.priority.displayName, valueColor: request.priority.color)
                        DetailRow(label: "Preferred Time", value: request.preferredTime.displayName)
                    }
                    
                    // Description Card
                    DetailCard(title: "Description") {
                        Text(request.description)
                            .font(.body)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    // Status Management Card (Admin Only)
                    if dataManager.isAdminLoggedIn {
                        DetailCard(title: "Update Status") {
                            Picker("Status", selection: $selectedStatus) {
                                ForEach(RequestStatus.allCases, id: \.self) { status in
                                    Text(status.displayName).tag(status)
                                }
                            }
                            .pickerStyle(SegmentedPickerStyle())
                            
                            Button(action: updateStatus) {
                                Text("Update Status")
                                    .appPrimaryButton(isDisabled: selectedStatus == request.status)
                            }
                            .disabled(selectedStatus == request.status)
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Request Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("Status Updated", isPresented: $showingSuccessAlert) {
                Button("OK") {
                    if selectedStatus == .completed {
                        dismiss()
                    }
                }
            } message: {
                Text("Request status has been updated to \(selectedStatus.displayName)")
            }
        }
    }
    
    private func updateStatus() {
        var updatedRequest = request
        updatedRequest.status = selectedStatus
        
        if selectedStatus == .completed {
            updatedRequest.completedDate = DateFormatter.appDateFormatter.string(from: Date())
        }
        
        dataManager.updateMaintenanceRequest(updatedRequest)
        showingSuccessAlert = true
    }
}

// MARK: - Detail Card
struct DetailCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
            
            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(AppTheme.Radius.md)
    }
}

// MARK: - Detail Row
struct DetailRow: View {
    let label: String
    let value: String
    var valueColor: Color?
    var isPhone: Bool = false
    
    var body: some View {
        HStack {
            Text(label)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            Spacer()
            
            if isPhone {
                Button(action: {
                    let cleaned = value.filter { $0.isNumber }
                    if let url = URL(string: "tel:\(cleaned)") {
                        UIApplication.shared.open(url)
                    }
                }) {
                    HStack(spacing: AppTheme.Spacing.xxs) {
                        Text(value)
                        Image(systemName: "phone.fill")
                            .font(.caption)
                    }
                    .foregroundColor(AppTheme.primaryPurple)
                }
            } else {
                Text(value)
                    .foregroundColor(valueColor ?? .primary)
            }
        }
        .font(.subheadline)
    }
}

// MARK: - Preview
struct MaintenanceRequestsView_Previews: PreviewProvider {
    static var previews: some View {
        MaintenanceRequestsView()
            .environmentObject(DataManager.shared)
    }
}