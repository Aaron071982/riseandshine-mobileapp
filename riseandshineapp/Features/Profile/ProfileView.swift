//
//  ProfileView.swift
//  RiseAndShine
//
//  Profile screen - enhanced with session history, PTO, and hours
//

import SwiftUI
import UserNotifications

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @State private var showSessionHistory = false
    @State private var showPTO = false
    @State private var showPayroll = false
    @State private var showDocuments = false
    @State private var showSettings = false
    @State private var hasAppeared = false
    
    private let mockData = RSMockData.shared
    
    // Mock data
    private var hoursThisWeek: Double {
        // Mock: calculate from completed sessions
        return 12.5
    }
    
    private var upcomingSessionsCount: Int {
        mockData.futureSessions.count
    }
    
    private var ptoBalance: Double {
        // Mock PTO balance in hours
        return 32.0
    }
    
    private var hoursThisPayPeriod: Double {
        // Mock hours for current pay period
        return 45.0
    }
    
    private var recentSessions: [RSSession] {
        // Last 3 completed sessions
        return mockData.todaySessions.filter { $0.status == "Completed" }.prefix(3).map { $0 }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Orange top bar with branding
                    RSTopBar()
                    
                    ScrollView {
                        VStack(spacing: 24) {
                            // Large title
                            HStack {
                                Text("Profile")
                                    .font(.rsLargeTitle)
                                    .foregroundColor(.rsTextPrimary)
                                Spacer()
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                            .padding(.top, 20)
                            
                            // Profile card (keep existing)
                            ProfileCard()
                                .padding(.horizontal, RSLayout.paddingScreen)
                                .opacity(hasAppeared ? 1 : 0)
                                .offset(y: hasAppeared ? 0 : 10)
                                .animation(.spring(response: 0.5, dampingFraction: 0.8), value: hasAppeared)
                            
                            // Quick Stats Row
                            HStack(spacing: 12) {
                                QuickStatCard(
                                    title: "Hours This Week",
                                    value: "\(Int(hoursThisWeek))h",
                                    subtitle: "\(Int(hoursThisWeek.truncatingRemainder(dividingBy: 1.0) * 60))m",
                                    icon: "clock.fill",
                                    color: .rsAccent
                                ) {
                                    showPayroll = true
                                }
                                
                                QuickStatCard(
                                    title: "Upcoming",
                                    value: "\(upcomingSessionsCount)",
                                    subtitle: "sessions",
                                    icon: "calendar",
                                    color: .rsAccent
                                ) {
                                    // Navigate to calendar or upcoming sessions
                                }
                                
                                QuickStatCard(
                                    title: "PTO Balance",
                                    value: "\(Int(ptoBalance))h",
                                    subtitle: "available",
                                    icon: "calendar.badge.clock",
                                    color: .rsSuccess
                                ) {
                                    showPTO = true
                                }
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                            .opacity(hasAppeared ? 1 : 0)
                            .offset(y: hasAppeared ? 0 : 10)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1), value: hasAppeared)
                            
                            // Session History
                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Session History")
                                            .font(.rsSectionHeader)
                                            .foregroundColor(.rsTextPrimary)
                                        
                                        Text("Recent completed sessions")
                                            .font(.rsSmall)
                                            .foregroundColor(.rsTextSecondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Button(action: {
                                        HapticFeedback.light()
                                        showSessionHistory = true
                                    }) {
                                        Text("View All")
                                            .font(.rsSmallBold)
                                            .foregroundColor(.rsAccent)
                                    }
                                }
                                .padding(.horizontal, RSLayout.paddingScreen)
                                
                                if recentSessions.isEmpty {
                                    VStack(spacing: 8) {
                                        Image(systemName: "clock.badge.questionmark")
                                            .font(.system(size: 32))
                                            .foregroundColor(.rsTextSecondary.opacity(0.5))
                                        
                                        Text("No recent sessions")
                                            .font(.rsBody)
                                            .foregroundColor(.rsTextSecondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 32)
                                } else {
                                    ForEach(Array(recentSessions.enumerated()), id: \.element.id) { index, session in
                                        SessionHistoryCard(session: session, index: index, hasAppeared: hasAppeared)
                                    }
                                }
                            }
                            
                            // Paid Time Off
                            PTOSection(
                                ptoBalance: ptoBalance,
                                onRequest: {
                                    HapticFeedback.light()
                                    showPTO = true
                                },
                                onViewDetails: {
                                    HapticFeedback.light()
                                    showPTO = true
                                },
                                hasAppeared: hasAppeared
                            )
                            
                            // Payroll & Hours
                            PayrollSection(
                                hoursThisPayPeriod: hoursThisPayPeriod,
                                hoursThisWeek: hoursThisWeek,
                                onViewDetails: {
                                    HapticFeedback.light()
                                    showPayroll = true
                                },
                                hasAppeared: hasAppeared
                            )
                            
                            // Missing Signatures section
                            MissingSignaturesSection(hasAppeared: hasAppeared)
                            
                            // Availability Requests section
                            AvailabilityRequestsSection(hasAppeared: hasAppeared)
                            
                            // Licenses & Certifications (keep existing)
                            LicensesSection(hasAppeared: hasAppeared)
                            
                            // Settings
                            SettingsSection(
                                onSettingsTap: {
                                    HapticFeedback.light()
                                    showSettings = true
                                },
                                hasAppeared: hasAppeared
                            )
                        }
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                hasAppeared = true
            }
            .sheet(isPresented: $showSessionHistory) {
                SessionHistoryView()
            }
            .sheet(isPresented: $showPTO) {
                PTOView()
            }
            .sheet(isPresented: $showPayroll) {
                PayrollView()
            }
            .sheet(isPresented: $showDocuments) {
                DocumentsView()
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
    }
}

// Profile Card (existing)
struct ProfileCard: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        RSCard {
            HStack(spacing: 16) {
                // Avatar
                ZStack {
                    Circle()
                        .fill(Color.rsAccentSoft)
                        .frame(width: 64, height: 64)
                    
                    Image(systemName: "person.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.rsAccent)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(appState.currentUser?.fullName ?? "Sarah Johnson")
                        .font(.rsBodyBold)
                        .foregroundColor(.rsTextPrimary)
                    
                    Text(appState.currentUser?.email ?? "sarah@example.com")
                        .font(.rsSmall)
                        .foregroundColor(.rsTextSecondary)
                    
                    RSPill("RBT", style: .scheduled)
                        .padding(.top, 4)
                }
                
                Spacer()
            }
        }
    }
}

// Quick Stat Card
struct QuickStatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            HapticFeedback.light()
            action()
        }) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
                
                Text(value)
                    .font(.rsSectionHeader)
                    .foregroundColor(.rsTextPrimary)
                
                Text(title)
                    .font(.rsSmall)
                    .foregroundColor(.rsTextSecondary)
                    .multilineTextAlignment(.center)
                
                Text(subtitle)
                    .font(.rsSmall)
                    .foregroundColor(.rsTextSecondary.opacity(0.8))
            }
            .frame(maxWidth: .infinity)
            .padding(RSLayout.paddingCard)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                    .stroke(color.opacity(0.3), lineWidth: 1)
            )
            .cornerRadius(RSLayout.cornerRadiusCard)
            .shadow(color: RSLayout.shadowColor, radius: RSLayout.shadowRadius, x: 0, y: RSLayout.shadowY)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// Session History Card
struct SessionHistoryCard: View {
    let session: RSSession
    let index: Int
    let hasAppeared: Bool
    
    var body: some View {
        RSCard {
            HStack(spacing: 12) {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.rsAccent)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(session.clientName)
                        .font(.rsBodyBold)
                        .foregroundColor(.rsTextPrimary)
                    
                    HStack(spacing: 12) {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.system(size: 10))
                                .foregroundColor(.rsTextSecondary)
                            Text("Today")
                                .font(.rsSmall)
                                .foregroundColor(.rsTextSecondary)
                        }
                        
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.system(size: 10))
                                .foregroundColor(.rsTextSecondary)
                            Text("\(session.startTime) - \(session.endTime)")
                                .font(.rsSmall)
                                .foregroundColor(.rsTextSecondary)
                        }
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 8) {
                    RSPill(session.status, style: session.status == "Completed" ? .completed : .scheduled)
                }
            }
        }
        .padding(.horizontal, RSLayout.paddingScreen)
        .opacity(hasAppeared ? 1 : 0)
        .offset(y: hasAppeared ? 0 : 20)
        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.1), value: hasAppeared)
    }
}

// PTO Section
struct PTOSection: View {
    let ptoBalance: Double
    let onRequest: () -> Void
    let onViewDetails: () -> Void
    let hasAppeared: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Paid Time Off")
                        .font(.rsSectionHeader)
                        .foregroundColor(.rsTextPrimary)
                    
                    Text("\(Int(ptoBalance)) hours available")
                        .font(.rsSmall)
                        .foregroundColor(.rsTextSecondary)
                }
                
                Spacer()
            }
            .padding(.horizontal, RSLayout.paddingScreen)
            
            RSCard {
                VStack(spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(Int(ptoBalance)) hours")
                                .font(.rsSectionHeader)
                                .foregroundColor(.rsTextPrimary)
                            
                            Text("Available for time off requests")
                                .font(.rsSmall)
                                .foregroundColor(.rsTextSecondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 32))
                            .foregroundColor(.rsSuccess)
                    }
                    
                    HStack(spacing: 12) {
                        RSSecondaryButton("View Details") {
                            onViewDetails()
                        }
                        
                        RSPrimaryButton("Request Time Off") {
                            onRequest()
                        }
                    }
                }
            }
            .padding(.horizontal, RSLayout.paddingScreen)
            .opacity(hasAppeared ? 1 : 0)
            .offset(y: hasAppeared ? 0 : 20)
            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.2), value: hasAppeared)
        }
    }
}

// Payroll Section
struct PayrollSection: View {
    let hoursThisPayPeriod: Double
    let hoursThisWeek: Double
    let onViewDetails: () -> Void
    let hasAppeared: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Payroll & Hours")
                        .font(.rsSectionHeader)
                        .foregroundColor(.rsTextPrimary)
                    
                    Text("Current pay period")
                        .font(.rsSmall)
                        .foregroundColor(.rsTextSecondary)
                }
                
                Spacer()
            }
            .padding(.horizontal, RSLayout.paddingScreen)
            
            RSCard {
                VStack(spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("\(Int(hoursThisPayPeriod)) hours")
                                .font(.rsSectionHeader)
                                .foregroundColor(.rsTextPrimary)
                            
                            Text("This pay period")
                                .font(.rsSmall)
                                .foregroundColor(.rsTextSecondary)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 8) {
                            Text("\(Int(hoursThisWeek)) hours")
                                .font(.rsBodyBold)
                                .foregroundColor(.rsAccent)
                            
                            Text("This week")
                                .font(.rsSmall)
                                .foregroundColor(.rsTextSecondary)
                        }
                    }
                    
                    Divider()
                        .background(Color.rsBorder)
                    
                    Button(action: {
                        HapticFeedback.light()
                        onViewDetails()
                    }) {
                        HStack {
                            Text("View Details")
                                .font(.rsBodyBold)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(.rsAccent)
                    }
                }
            }
            .padding(.horizontal, RSLayout.paddingScreen)
            .opacity(hasAppeared ? 1 : 0)
            .offset(y: hasAppeared ? 0 : 20)
            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.3), value: hasAppeared)
        }
    }
}

// Licenses Section
struct LicensesSection: View {
    let hasAppeared: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            RSSectionHeader("Licenses & Certifications")
                .padding(.horizontal, RSLayout.paddingScreen)
            
            RSCard {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("RBT Certification")
                                .font(.rsBodyBold)
                                .foregroundColor(.rsTextPrimary)
                            
                            Text("License #12345")
                                .font(.rsSmall)
                                .foregroundColor(.rsTextSecondary)
                        }
                        
                        Spacer()
                        
                        RSPill("Active", style: .completed)
                    }
                    
                    Divider()
                        .background(Color.rsBorder)
                    
                    HStack {
                        Text("Expires:")
                            .font(.rsSmall)
                            .foregroundColor(.rsTextSecondary)
                        Spacer()
                        Text("December 31, 2025")
                            .font(.rsSmall)
                            .foregroundColor(.rsTextPrimary)
                    }
                }
            }
            .padding(.horizontal, RSLayout.paddingScreen)
            .opacity(hasAppeared ? 1 : 0)
            .offset(y: hasAppeared ? 0 : 20)
            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.4), value: hasAppeared)
        }
    }
}

// Settings Section
struct SettingsSection: View {
    @EnvironmentObject var appState: AppState
    let onSettingsTap: () -> Void
    let hasAppeared: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            RSSectionHeader("Settings")
                .padding(.horizontal, RSLayout.paddingScreen)
            
            RSCard {
                VStack(spacing: 0) {
                    SettingsRow(
                        icon: "bell",
                        title: "Notifications",
                        action: onSettingsTap
                    )
                    
                    Divider()
                        .background(Color.rsBorder)
                    
                    SettingsRow(
                        icon: "lock",
                        title: "Change Password",
                        action: onSettingsTap
                    )
                    
                    Divider()
                        .background(Color.rsBorder)
                    
                    SettingsRow(
                        icon: "questionmark.circle",
                        title: "Contact Support",
                        action: onSettingsTap
                    )
                    
                    Divider()
                        .background(Color.rsBorder)
                    
                    SettingsRow(
                        icon: "arrow.right.square",
                        title: "Log Out",
                        isDestructive: true,
                        action: {
                            HapticFeedback.medium()
                            appState.logout()
                        }
                    )
                }
            }
            .padding(.horizontal, RSLayout.paddingScreen)
            .opacity(hasAppeared ? 1 : 0)
            .offset(y: hasAppeared ? 0 : 20)
            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.5), value: hasAppeared)
        }
    }
}

// Settings Row
struct SettingsRow: View {
    let icon: String
    let title: String
    var isDestructive: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            HapticFeedback.light()
            action()
        }) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(isDestructive ? .rsError : .rsAccent)
                    .frame(width: 24)
                
                Text(title)
                    .font(.rsBody)
                    .foregroundColor(isDestructive ? .rsError : .rsTextPrimary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(.rsTextSecondary)
            }
            .padding(.vertical, 12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Detail Views

// Session History View
struct SessionHistoryView: View {
    @Environment(\.dismiss) var dismiss
    @State private var selectedFilter: HistoryFilter = .all
    @State private var selectedClient: String? = nil
    
    enum HistoryFilter {
        case all
        case thisWeek
        case thisMonth
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        // Filters
                        HStack(spacing: 12) {
                            FilterPill("All", isSelected: selectedFilter == .all) {
                                selectedFilter = .all
                            }
                            
                            FilterPill("This Week", isSelected: selectedFilter == .thisWeek) {
                                selectedFilter = .thisWeek
                            }
                            
                            FilterPill("This Month", isSelected: selectedFilter == .thisMonth) {
                                selectedFilter = .thisMonth
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        .padding(.top, 8)
                        
                        // Session list
                        ForEach(0..<10, id: \.self) { index in
                            SessionHistoryCard(
                                session: RSSession(
                                    id: "\(index)",
                                    clientName: "Client \(index + 1)",
                                    startTime: "9:00 AM",
                                    endTime: "10:30 AM",
                                    location: "Home",
                                    status: "Completed",
                                    clockInAt: "9:00 AM",
                                    clockOutAt: "10:30 AM",
                                    date: Date()
                                ),
                                index: index,
                                hasAppeared: true
                            )
                        }
                    }
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("Session History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        HapticFeedback.light()
                        dismiss()
                    }
                    .foregroundColor(.rsAccent)
                }
                #else
                ToolbarItem(placement: .automatic) {
                    Button("Done") {
                        HapticFeedback.light()
                        dismiss()
                    }
                    .foregroundColor(.rsAccent)
                }
                #endif
            }
        }
    }
}

// Filter Pill
struct FilterPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    init(_ title: String, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.isSelected = isSelected
        self.action = action
    }
    
    var body: some View {
        Button(action: {
            HapticFeedback.light()
            action()
        }) {
            Text(title)
                .font(.rsSmallBold)
                .foregroundColor(isSelected ? .white : .rsAccent)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.rsAccent : Color.rsAccentSoft)
                .cornerRadius(RSLayout.cornerRadiusPill)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// PTO View
struct PTOView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Balance card
                        RSCard {
                            VStack(spacing: 12) {
                                Text("32 hours")
                                    .font(.rsLargeTitle)
                                    .foregroundColor(.rsTextPrimary)
                                
                                Text("Available PTO")
                                    .font(.rsBody)
                                    .foregroundColor(.rsTextSecondary)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        .padding(.top, 8)
                        
                        // Request button
                        RSPrimaryButton("Request Time Off") {
                            HapticFeedback.medium()
                            // Handle request
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Pending requests
                        VStack(alignment: .leading, spacing: 16) {
                            RSSectionHeader("Pending Requests")
                                .padding(.horizontal, RSLayout.paddingScreen)
                            
                            Text("No pending requests")
                                .font(.rsBody)
                                .foregroundColor(.rsTextSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 32)
                        }
                        
                        // Approved time off
                        VStack(alignment: .leading, spacing: 16) {
                            RSSectionHeader("Approved Time Off")
                                .padding(.horizontal, RSLayout.paddingScreen)
                            
                            Text("No approved time off")
                                .font(.rsBody)
                                .foregroundColor(.rsTextSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 32)
                        }
                    }
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("Paid Time Off")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        HapticFeedback.light()
                        dismiss()
                    }
                    .foregroundColor(.rsAccent)
                }
                #else
                ToolbarItem(placement: .automatic) {
                    Button("Done") {
                        HapticFeedback.light()
                        dismiss()
                    }
                    .foregroundColor(.rsAccent)
                }
                #endif
            }
        }
    }
}

// Payroll View
struct PayrollView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Summary card
                        RSCard {
                            VStack(spacing: 16) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("45 hours")
                                            .font(.rsSectionHeader)
                                            .foregroundColor(.rsTextPrimary)
                                        
                                        Text("This pay period")
                                            .font(.rsSmall)
                                            .foregroundColor(.rsTextSecondary)
                                    }
                                    
                                    Spacer()
                                    
                                    VStack(alignment: .trailing, spacing: 4) {
                                        Text("12.5 hours")
                                            .font(.rsBodyBold)
                                            .foregroundColor(.rsAccent)
                                        
                                        Text("This week")
                                            .font(.rsSmall)
                                            .foregroundColor(.rsTextSecondary)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        .padding(.top, 8)
                        
                        // Clock in/out history
                        VStack(alignment: .leading, spacing: 16) {
                            RSSectionHeader("Clock In/Out History")
                                .padding(.horizontal, RSLayout.paddingScreen)
                            
                            ForEach(0..<5, id: \.self) { index in
                                RSCard {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Alex Martinez")
                                                .font(.rsBodyBold)
                                                .foregroundColor(.rsTextPrimary)
                                            
                                            Text("Today • 9:00 AM - 10:30 AM")
                                                .font(.rsSmall)
                                                .foregroundColor(.rsTextSecondary)
                                        }
                                        
                                        Spacer()
                                        
                                        Text("1.5h")
                                            .font(.rsBodyBold)
                                            .foregroundColor(.rsAccent)
                                    }
                                }
                                .padding(.horizontal, RSLayout.paddingScreen)
                            }
                        }
                        
                        // Report issue button
                        Button(action: {
                            HapticFeedback.light()
                            // Handle report issue
                        }) {
                            HStack {
                                Image(systemName: "exclamationmark.triangle")
                                    .font(.system(size: 14))
                                Text("Report an Issue")
                                    .font(.rsBodyBold)
                            }
                            .foregroundColor(.rsError)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.rsError.opacity(0.1))
                            .cornerRadius(RSLayout.cornerRadiusPill)
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                    }
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("Payroll & Hours")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        HapticFeedback.light()
                        dismiss()
                    }
                    .foregroundColor(.rsAccent)
                }
                #else
                ToolbarItem(placement: .automatic) {
                    Button("Done") {
                        HapticFeedback.light()
                        dismiss()
                    }
                    .foregroundColor(.rsAccent)
                }
                #endif
            }
        }
    }
}

// Documents View (placeholder)
struct DocumentsView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        Text("Documents & Compliance")
                            .font(.rsSectionHeader)
                            .foregroundColor(.rsTextPrimary)
                            .padding(.top, 8)
                        
                        Text("Coming soon")
                            .font(.rsBody)
                            .foregroundColor(.rsTextSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                    }
                    .padding(.horizontal, RSLayout.paddingScreen)
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("Documents")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        HapticFeedback.light()
                        dismiss()
                    }
                    .foregroundColor(.rsAccent)
                }
                #else
                ToolbarItem(placement: .automatic) {
                    Button("Done") {
                        HapticFeedback.light()
                        dismiss()
                    }
                    .foregroundColor(.rsAccent)
                }
                #endif
            }
        }
    }
}

// Missing Signatures Section
struct MissingSignaturesSection: View {
    @EnvironmentObject var appContainer: AppContainer
    @State private var missingSignatureSessions: [Session] = []
    @State private var isLoading = false
    let hasAppeared: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Missing Signatures")
                        .font(.rsSectionHeader)
                        .foregroundColor(.rsTextPrimary)
                    
                    Text("Sessions requiring guardian signature")
                        .font(.rsSmall)
                        .foregroundColor(.rsTextSecondary)
                }
                
                Spacer()
                
                if !missingSignatureSessions.isEmpty {
                    RSPill("\(missingSignatureSessions.count)", style: .error)
                }
            }
            .padding(.horizontal, RSLayout.paddingScreen)
            
            if isLoading {
                ProgressView()
                    .padding(.vertical, 20)
            } else if missingSignatureSessions.isEmpty {
                RSCard {
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.rsSuccess)
                        
                        Text("All signatures collected")
                            .font(.rsBodyBold)
                            .foregroundColor(.rsTextPrimary)
                        
                        Text("No sessions require signatures")
                            .font(.rsSmall)
                            .foregroundColor(.rsTextSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
                }
                .padding(.horizontal, RSLayout.paddingScreen)
            } else {
                ForEach(missingSignatureSessions.prefix(3)) { session in
                    RSCard {
                        HStack(spacing: 16) {
                            Image(systemName: "signature")
                                .font(.system(size: 24))
                                .foregroundColor(.rsError)
                            
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Session - \(formatDate(session.date))")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                Text("\(formatTime(session.startTime)) - \(formatTime(session.endTime))")
                                    .font(.rsSmall)
                                    .foregroundColor(.rsTextSecondary)
                                
                                if let reason = session.signatureMissingReason {
                                    Text("Reason: \(reason)")
                                        .font(.rsSmall)
                                        .foregroundColor(.rsError)
                                        .padding(.top, 4)
                                }
                            }
                            
                            Spacer()
                            
                            RSPill("Required", style: .error)
                        }
                    }
                    .padding(.horizontal, RSLayout.paddingScreen)
                }
            }
        }
        .opacity(hasAppeared ? 1 : 0)
        .offset(y: hasAppeared ? 0 : 20)
        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.4), value: hasAppeared)
        .onAppear {
            loadMissingSignatures()
        }
    }
    
    @MainActor
    private func loadMissingSignatures() {
        isLoading = true
        Task {
            do {
                // Fetch sessions for the current month to find ones needing signatures
                let sessions = try await appContainer.scheduleService.fetchSessions(forMonth: Date())
                
                // Filter for sessions needing signatures (completed but not signed)
                missingSignatureSessions = sessions.filter { session in
                    session.needsSignature
                }.sorted { session1, session2 in
                    guard let date1 = session1.dateValue, let date2 = session2.dateValue else { return false }
                    return date1 > date2 // Most recent first
                }
            } catch {
                // Handle error
                print("Error loading missing signatures: \(error)")
            }
            isLoading = false
        }
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: dateString) {
            formatter.dateStyle = .medium
            formatter.timeStyle = .none
            return formatter.string(from: date)
        }
        return dateString
    }
    
    private func formatTime(_ timeString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        if let date = formatter.date(from: timeString) {
            formatter.dateFormat = "h:mm a"
            return formatter.string(from: date)
        }
        return timeString
    }
}

// Availability Requests Section
struct AvailabilityRequestsSection: View {
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    @State private var availabilityRequests: [AvailabilityRequest] = []
    @State private var isLoading = false
    @State private var showAvailabilityTimesheet = false
    let hasAppeared: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Availability Requests")
                        .font(.rsSectionHeader)
                        .foregroundColor(.rsTextPrimary)
                    
                    Text("Request more hours")
                        .font(.rsSmall)
                        .foregroundColor(.rsTextSecondary)
                }
                
                Spacer()
                
                Button(action: {
                    HapticFeedback.light()
                    showAvailabilityTimesheet = true
                }) {
                    Text("Request")
                        .font(.rsSmallBold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.rsAccent)
                        .cornerRadius(RSLayout.cornerRadiusPill)
                }
            }
            .padding(.horizontal, RSLayout.paddingScreen)
            
            if isLoading {
                ProgressView()
                    .padding(.vertical, 20)
            } else if availabilityRequests.isEmpty {
                RSCard {
                    VStack(spacing: 12) {
                        Image(systemName: "calendar.badge.plus")
                            .font(.system(size: 40))
                            .foregroundColor(.rsTextSecondary.opacity(0.5))
                        
                        Text("No availability requests")
                            .font(.rsBodyBold)
                            .foregroundColor(.rsTextPrimary)
                        
                        Text("Tap 'Request' to submit an availability request")
                            .font(.rsSmall)
                            .foregroundColor(.rsTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
                }
                .padding(.horizontal, RSLayout.paddingScreen)
            } else {
                ForEach(availabilityRequests.prefix(3)) { request in
                    AvailabilityRequestCard(request: request)
                        .padding(.horizontal, RSLayout.paddingScreen)
                }
            }
        }
        .opacity(hasAppeared ? 1 : 0)
        .offset(y: hasAppeared ? 0 : 20)
        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.5), value: hasAppeared)
        .onAppear {
            loadAvailabilityRequests()
        }
        .sheet(isPresented: $showAvailabilityTimesheet) {
            AvailabilityTimesheetView(selectedDate: Date())
                .environmentObject(appState)
                .environmentObject(appContainer)
        }
        .onChange(of: showAvailabilityTimesheet) { oldValue, newValue in
            if !newValue {
                // Reload availability requests when sheet is dismissed
                loadAvailabilityRequests()
            }
        }
    }
    
    @MainActor
    private func loadAvailabilityRequests() {
        isLoading = true
        Task {
            do {
                availabilityRequests = try await appContainer.availabilityService.fetchAvailabilityRequests()
                    .sorted { $0.createdAt > $1.createdAt } // Most recent first
            } catch {
                // Handle error
            }
            isLoading = false
        }
    }
}

// Availability Request Card
struct AvailabilityRequestCard: View {
    let request: AvailabilityRequest
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: request.weekStartDate)
    }
    
    private var selectedBlocksCount: Int {
        request.blocks.filter { $0.isSelected }.count
    }
    
    var body: some View {
        RSCard {
            HStack(spacing: 16) {
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: 24))
                    .foregroundColor(statusColor)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("Week of \(formattedDate)")
                        .font(.rsBodyBold)
                        .foregroundColor(.rsTextPrimary)
                    
                    Text("\(selectedBlocksCount) time blocks selected")
                        .font(.rsSmall)
                        .foregroundColor(.rsTextSecondary)
                }
                
                Spacer()
                
                RSPill(
                    request.status.rawValue.capitalized,
                    style: request.status == .approved ? .completed : request.status == .rejected ? .error : .scheduled
                )
            }
        }
    }
    
    private var statusColor: Color {
        switch request.status {
        case .approved:
            return .rsSuccess
        case .rejected:
            return .rsError
        case .pending:
            return .rsAccent
        }
    }
}

// Settings View
struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    
    @State private var notificationsEnabled: Bool = false
    @State private var showPermissionAlert = false
    @State private var permissionDenied = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.rsBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Notifications Section
                        VStack(alignment: .leading, spacing: 16) {
                            RSSectionHeader("Notifications")
                                .padding(.horizontal, RSLayout.paddingScreen)
                            
                            RSCard {
                                VStack(spacing: 0) {
                                    HStack {
                                        Image(systemName: "bell.fill")
                                            .font(.system(size: 20))
                                            .foregroundColor(.rsAccent)
                                            .frame(width: 24)
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Enable Notifications")
                                                .font(.rsBodyBold)
                                                .foregroundColor(.rsTextPrimary)
                                            
                                            Text("Get reminders for sessions and signatures")
                                                .font(.rsSmall)
                                                .foregroundColor(.rsTextSecondary)
                                        }
                                        
                                        Spacer()
                                        
                                        Toggle("", isOn: $notificationsEnabled)
                                            .tint(.rsAccent)
                                            .onChange(of: notificationsEnabled) { oldValue, newValue in
                                                handleNotificationToggle(enabled: newValue)
                                            }
                                    }
                                    .padding(.vertical, 12)
                                    
                                    if permissionDenied {
                                        Divider()
                                            .background(Color.rsBorder)
                                        
                                        HStack {
                                            Image(systemName: "exclamationmark.triangle.fill")
                                                .font(.system(size: 14))
                                                .foregroundColor(.rsError)
                                            
                                            Text("Notifications are disabled. Enable them in Settings.")
                                                .font(.rsSmall)
                                                .foregroundColor(.rsError)
                                        }
                                        .padding(.vertical, 12)
                                        .padding(.horizontal, 4)
                                    }
                                }
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                            
                            if notificationsEnabled && !permissionDenied {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("You'll receive notifications for:")
                                        .font(.rsSmall)
                                        .foregroundColor(.rsTextSecondary)
                                        .padding(.horizontal, RSLayout.paddingScreen)
                                    
                                    VStack(alignment: .leading, spacing: 6) {
                                        NotificationFeatureRow("Session reminders (10 min before)")
                                        NotificationFeatureRow("Clock in/out reminders")
                                        NotificationFeatureRow("Signature reminders")
                                    }
                                    .padding(.horizontal, RSLayout.paddingScreen)
                                }
                            }
                        }
                        .padding(.top, 8)
                        
                        // Account Section
                        VStack(alignment: .leading, spacing: 16) {
                            RSSectionHeader("Account")
                                .padding(.horizontal, RSLayout.paddingScreen)
                            
                            RSCard {
                                VStack(spacing: 0) {
                                    SettingsRow(
                                        icon: "lock",
                                        title: "Change Password",
                                        action: {
                                            HapticFeedback.light()
                                            // Handle change password
                                        }
                                    )
                                    
                                    Divider()
                                        .background(Color.rsBorder)
                                    
                                    SettingsRow(
                                        icon: "questionmark.circle",
                                        title: "Contact Support",
                                        action: {
                                            HapticFeedback.light()
                                            // Handle contact support
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                        }
                    }
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                notificationsEnabled = appState.notificationsEnabled
                checkNotificationPermission()
            }
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        HapticFeedback.light()
                        dismiss()
                    }
                    .foregroundColor(.rsAccent)
                }
                #else
                ToolbarItem(placement: .automatic) {
                    Button("Done") {
                        HapticFeedback.light()
                        dismiss()
                    }
                    .foregroundColor(.rsAccent)
                }
                #endif
            }
            .alert("Enable Notifications", isPresented: $showPermissionAlert) {
                Button("Settings") {
                    #if os(iOS)
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                    #endif
                }
                Button("Cancel", role: .cancel) {
                    notificationsEnabled = false
                }
            } message: {
                Text("Please enable notifications in Settings to receive session and signature reminders.")
            }
        }
    }
    
    private func handleNotificationToggle(enabled: Bool) {
        HapticFeedback.light()
        
        if enabled {
            Task {
                let granted = await NotificationManager.shared.requestPermission()
                await MainActor.run {
                    if granted {
                        appState.setNotificationsEnabled(true)
                        permissionDenied = false
                    } else {
                        notificationsEnabled = false
                        permissionDenied = true
                        showPermissionAlert = true
                    }
                }
            }
        } else {
            appState.setNotificationsEnabled(false)
            NotificationManager.shared.clearAllNotifications()
            permissionDenied = false
        }
    }
    
    private func checkNotificationPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                permissionDenied = settings.authorizationStatus == .denied
                if settings.authorizationStatus == .authorized {
                    notificationsEnabled = appState.notificationsEnabled
                }
            }
        }
    }
}

struct NotificationFeatureRow: View {
    let text: String
    
    init(_ text: String) {
        self.text = text
    }
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 12))
                .foregroundColor(.rsSuccess)
            
            Text(text)
                .font(.rsSmall)
                .foregroundColor(.rsTextSecondary)
        }
    }
}
