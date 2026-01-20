//
//  HomeView.swift
//  RiseAndShine
//
//  Home screen - premium white design with enhanced interactions
//

import SwiftUI
#if canImport(MapKit)
import MapKit
#endif

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var appContainer: AppContainer
    @State private var selectedSession: RSSession?
    @State private var showClockInOut = false
    @State private var hasAppeared = false
    @State private var isClockedIn = false
    @State private var clockInTime: Date?
    @State private var showActiveSession = false
    @State private var pressedButtonId: String?
    @State private var currentClockOutSession: Session?
    @State private var currentClockOutClientName: String = "Client"
    
    private let mockData = RSMockData.shared
    
    // Group sessions
    private var currentSessions: [RSSession] {
        mockData.todaySessions.filter { $0.status == "Scheduled" }
    }
    
    private var completedSessions: [RSSession] {
        mockData.todaySessions.filter { $0.status == "Completed" }
    }
    
    private var futureSessions: [RSSession] {
        mockData.futureSessions.sorted { session1, session2 in
            guard let date1 = session1.date, let date2 = session2.date else { return false }
            return date1 < date2
        }
    }
    
    private func formatFutureDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInTomorrow(date) {
            return "Tomorrow"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "EEEE, MMMM d"
            return formatter.string(from: date)
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // White background with focus mode dimming
                Color.white
                    .ignoresSafeArea()
                    .opacity(showActiveSession ? 0.95 : 1.0)
                    .animation(.easeInOut(duration: 0.3), value: showActiveSession)
                
                VStack(spacing: 0) {
                    // Orange top bar with branding
                    RSTopBar()
                    
                    ScrollView {
                        VStack(spacing: 24) {
                            // Large title
                            HStack {
                                Text("Home")
                                    .font(.rsLargeTitle)
                                    .foregroundColor(.rsTextPrimary)
                                Spacer()
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                            .padding(.top, 20)
                            
                            // Greeting card - white with orange accent
                            VStack(spacing: 12) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(greeting)
                                            .font(.rsSectionHeader)
                                            .foregroundColor(.rsTextPrimary)
                                        
                                        Text(formattedDate)
                                            .font(.rsBody)
                                            .foregroundColor(.rsTextSecondary)
                                        
                                        Text("You have \(mockData.todaySessions.count) session\(mockData.todaySessions.count == 1 ? "" : "s") scheduled today")
                                            .font(.rsSmall)
                                            .foregroundColor(.rsTextSecondary)
                                            .padding(.top, 4)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "calendar.badge.clock")
                                        .font(.system(size: 32))
                                        .foregroundColor(.rsAccent)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(RSLayout.paddingCard)
                            .background(
                                LinearGradient(
                                    colors: [Color.white, Color.rsAccentSoft.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                                    .stroke(
                                        LinearGradient(
                                            colors: [Color.rsAccent, Color.rsAccent.opacity(0.5)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 2
                                    )
                            )
                            .cornerRadius(RSLayout.cornerRadiusCard)
                            .shadow(color: RSLayout.shadowColor, radius: RSLayout.shadowRadius, x: 0, y: RSLayout.shadowY)
                            .padding(.horizontal, RSLayout.paddingScreen)
                            .opacity(hasAppeared ? 1 : 0)
                            .offset(y: hasAppeared ? 0 : 10)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8), value: hasAppeared)
                            
                            // Clock In/Out card - PRIMARY ACTION with enhanced elevation
                            // Always show card area to prevent white screen
                            Group {
                                if let firstSession = currentSessions.first {
                                    ClockInOutCard(
                                        session: firstSession,
                                        isClockedIn: $isClockedIn,
                                        clockInTime: $clockInTime,
                                        showActiveSession: $showActiveSession,
                                        onTap: {
                                            HapticFeedback.medium()
                                            // Convert RSSession to Session for clock out - do it immediately
                                            if let rssession = currentSessions.first {
                                                // Prepare session data synchronously
                                                let session = convertToSession(rssession)
                                                currentClockOutClientName = rssession.clientName
                                                currentClockOutSession = session
                                                // Show sheet immediately - no delay needed
                                                showClockInOut = true
                                            }
                                        }
                                    )
                                } else {
                                    // Empty state or skeleton
                                    ClockInOutSkeletonCard()
                                }
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                            .opacity(hasAppeared ? 1 : 0.8) // Show immediately with slight fade
                            .offset(y: hasAppeared ? 0 : 10)
                            .animation(.spring(response: 0.4, dampingFraction: 0.75).delay(0.05), value: hasAppeared)
                            
                            // Current / Next Sessions
                            if !currentSessions.isEmpty {
                                VStack(alignment: .leading, spacing: 20) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Current / Next")
                                                .font(.rsSectionHeader)
                                                .foregroundColor(.rsTextPrimary)
                                            
                                            Text("Tap a session to view assessments")
                                                .font(.rsSmall)
                                                .foregroundColor(.rsTextSecondary)
                                        }
                                        
                                        Spacer()
                                    }
                                    .padding(.horizontal, RSLayout.paddingScreen)
                                    
                                    ForEach(Array(currentSessions.enumerated()), id: \.element.id) { index, session in
                                        SessionCard(
                                            session: session,
                                            index: index,
                                            hasAppeared: hasAppeared,
                                            onTap: {
                                                HapticFeedback.light()
                                                selectedSession = session
                                            },
                                            onLongPress: {
                                                HapticFeedback.medium()
                                                // Show contextual actions
                                            }
                                        )
                                    }
                                }
                            }
                            
                            // Completed Today
                            if !completedSessions.isEmpty {
                                VStack(alignment: .leading, spacing: 20) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Completed Today")
                                                .font(.rsSectionHeader)
                                                .foregroundColor(.rsTextPrimary)
                                            
                                            Text("\(completedSessions.count) session\(completedSessions.count == 1 ? "" : "s") completed")
                                                .font(.rsSmall)
                                                .foregroundColor(.rsTextSecondary)
                                        }
                                        
                                        Spacer()
                                    }
                                    .padding(.horizontal, RSLayout.paddingScreen)
                                    
                                    ForEach(Array(completedSessions.enumerated()), id: \.element.id) { index, session in
                                        SessionCard(
                                            session: session,
                                            index: index,
                                            hasAppeared: hasAppeared,
                                            onTap: {
                                                HapticFeedback.light()
                                                selectedSession = session
                                            },
                                            onLongPress: {
                                                HapticFeedback.medium()
                                            }
                                        )
                                    }
                                }
                            }
                            
                            // Upcoming Sessions
                            if !futureSessions.isEmpty {
                                VStack(alignment: .leading, spacing: 20) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Upcoming Sessions")
                                                .font(.rsSectionHeader)
                                                .foregroundColor(.rsTextPrimary)
                                            
                                            Text("Next 7 days")
                                                .font(.rsSmall)
                                                .foregroundColor(.rsTextSecondary)
                                        }
                                        
                                        Spacer()
                                    }
                                    .padding(.horizontal, RSLayout.paddingScreen)
                                    
                                    // Group by date
                                    let groupedSessions = Dictionary(grouping: futureSessions) { session -> Date in
                                        guard let date = session.date else { return Date() }
                                        return Calendar.current.startOfDay(for: date)
                                    }
                                    
                                    ForEach(Array(groupedSessions.keys.sorted().enumerated()), id: \.element) { dateIndex, date in
                                        let sessionsForDate = groupedSessions[date] ?? []
                                        
                                        VStack(alignment: .leading, spacing: 12) {
                                            // Date header
                                            HStack {
                                                Text(formatFutureDate(date))
                                                    .font(.rsBodyBold)
                                                    .foregroundColor(.rsTextPrimary)
                                                
                                                Spacer()
                                                
                                                Text("\(sessionsForDate.count) session\(sessionsForDate.count == 1 ? "" : "s")")
                                                    .font(.rsSmall)
                                                    .foregroundColor(.rsTextSecondary)
                                            }
                                            .padding(.horizontal, RSLayout.paddingScreen)
                                            
                                            // Sessions for this date
                                            ForEach(Array(sessionsForDate.enumerated()), id: \.element.id) { index, session in
                                                SessionCard(
                                                    session: session,
                                                    index: dateIndex * 10 + index,
                                                    hasAppeared: hasAppeared,
                                                    onTap: {
                                                        HapticFeedback.light()
                                                        selectedSession = session
                                                    },
                                                    onLongPress: {
                                                        HapticFeedback.medium()
                                                    }
                                                )
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                hasAppeared = true
            }
            .sheet(item: $selectedSession) { rssession in
                let session = self.convertToSession(rssession)
                AssessmentFlowView(session: session, clientName: rssession.clientName)
                    .environmentObject(appState)
                    .environmentObject(appContainer)
            }
            .sheet(isPresented: $showClockInOut) {
                Group {
                    if let session = currentClockOutSession {
                        ClockInOutSheet(
                            session: session,
                            clientName: currentClockOutClientName,
                            isClockedIn: $isClockedIn,
                            clockInTime: $clockInTime,
                            showActiveSession: $showActiveSession,
                            onClockIn: { sessionId in
                                Task {
                                    let success = await performClockIn(sessionId: sessionId)
                                    if success {
                                        showClockInOut = false
                                    }
                                }
                            },
                            onClockOut: { signature, guardianUnavailable in
                                Task {
                                    let success = await performClockOut(sessionId: session.id, signature: signature, guardianUnavailable: guardianUnavailable)
                                    if success {
                                        isClockedIn = false
                                        showActiveSession = false
                                        showClockInOut = false
                                    }
                                }
                            }
                        )
                        .environmentObject(appContainer)
                        .environmentObject(appState)
                        .presentationDetents([.large])
                        .presentationDragIndicator(.visible)
                    } else {
                        // Loading state while session is being prepared
                        ZStack {
                            Color.rsBackground
                                .ignoresSafeArea()
                            ProgressView()
                                .tint(.rsAccent)
                        }
                        .presentationDetents([.large])
                    }
                }
            }
        }
    }
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let firstName = appState.currentUser?.firstName ?? "Sarah"
        
        if hour < 12 {
            return "Good morning, \(firstName)"
        } else if hour < 17 {
            return "Good afternoon, \(firstName)"
        } else {
            return "Good evening, \(firstName)"
        }
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: Date())
    }
    
    private func convertToSession(_ rssession: RSSession) -> Session {
        // Convert RSSession (mock data) to Session (service model)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dateString = rssession.date.map { dateFormatter.string(from: $0) } ?? dateFormatter.string(from: Date())
        
        // Parse time strings (e.g., "9:00 AM" -> "09:00")
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "h:mm a"
        var startTimeString = rssession.startTime
        var endTimeString = rssession.endTime
        
        if let startDate = timeFormatter.date(from: rssession.startTime) {
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            startTimeString = formatter.string(from: startDate)
        }
        
        if let endDate = timeFormatter.date(from: rssession.endTime) {
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            endTimeString = formatter.string(from: endDate)
        }
        
        let sessionStatus: SessionStatus = rssession.status == "Completed" ? .completed : rssession.status == "Canceled" ? .canceled : .scheduled
        
        return Session(
            id: rssession.id,
            clientId: rssession.clientName, // Use clientName as clientId for now
            date: dateString,
            startTime: startTimeString,
            endTime: endTimeString,
            locationName: rssession.location,
            address: "",
            status: sessionStatus,
            attendance: .unmarked,
            clockInAt: nil,
            clockOutAt: nil
        )
    }
    
    @MainActor
    private func performClockIn(sessionId: String) async -> Bool {
        do {
            _ = try await appContainer.scheduleService.clockIn(sessionId: sessionId)
            clockInTime = Date()
            isClockedIn = true
            showActiveSession = true
            appState.showToast("Clocked in successfully", type: .success)
            return true
        } catch {
            appState.showToast("Failed to clock in: \(error.localizedDescription)", type: .error)
            return false
        }
    }
    
    @MainActor
    private func performClockOut(sessionId: String, signature: SignaturePayload?, guardianUnavailable: GuardianUnavailablePayload?) async -> Bool {
        do {
            let updatedSession = try await appContainer.scheduleService.clockOut(
                sessionId: sessionId,
                signature: signature,
                guardianUnavailable: guardianUnavailable
            )
            
            // Cancel notifications and schedule signature reminder if needed
            NotificationManager.shared.cancelNotifications(for: sessionId)
            
            if updatedSession.signatureStatus != .signed {
                await NotificationManager.shared.scheduleSignatureReminder(for: updatedSession)
            }
            
            appState.showToast("Clocked out successfully", type: .success)
            return true
        } catch {
            appState.showToast("Failed to clock out: \(error.localizedDescription)", type: .error)
            return false
        }
    }
}

// Enhanced Clock In/Out Card with animations
struct ClockInOutCard: View {
    let session: RSSession
    @Binding var isClockedIn: Bool
    @Binding var clockInTime: Date?
    @Binding var showActiveSession: Bool
    let onTap: () -> Void
    
    @State private var showTimer = false
    @State private var pulseCompleted = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with gradient
            HStack {
                HStack(spacing: 12) {
                    Image(systemName: isClockedIn ? "clock.fill" : "clock.badge")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                        .symbolEffect(.bounce, value: isClockedIn)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Clock In/Out")
                            .font(.rsBodyBold)
                            .foregroundColor(.white)
                        
                        Text(isClockedIn ? "Session in progress" : "Track your session time")
                            .font(.rsSmall)
                            .foregroundColor(.white.opacity(0.9))
                    }
                }
                
                Spacer()
                
                if isClockedIn {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.white)
                        .transition(.scale.combined(with: .opacity))
                } else {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.white.opacity(0.9))
                }
            }
            .padding(RSLayout.paddingCard)
            .background(
                LinearGradient(
                    colors: [Color.rsAccent, Color.rsAccent.opacity(0.85), Color.rsAccent.opacity(0.75)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            
            // Content area
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "person.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.rsAccent)
                        
                        Text(session.clientName)
                            .font(.rsBodyBold)
                            .foregroundColor(.rsTextPrimary)
                    }
                    
                    HStack(spacing: 16) {
                        HStack(spacing: 6) {
                            Image(systemName: "clock")
                                .font(.system(size: 12))
                                .foregroundColor(.rsTextSecondary)
                            Text("\(session.startTime) - \(session.endTime)")
                                .font(.rsSmall)
                                .foregroundColor(.rsTextSecondary)
                        }
                        
                        HStack(spacing: 6) {
                            Image(systemName: "timer")
                                .font(.system(size: 12))
                                .foregroundColor(.rsTextSecondary)
                            Text("\(calculateDuration(start: session.startTime, end: session.endTime)) duration")
                                .font(.rsSmall)
                                .foregroundColor(.rsTextSecondary)
                        }
                    }
                }
                
                Divider()
                    .background(Color.rsBorder)
                
                if isClockedIn, let clockIn = clockInTime {
                    // Active session state with timer
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 8) {
                            Image(systemName: "play.circle.fill")
                                .font(.system(size: 18))
                                .foregroundColor(.rsAccent)
                            
                            Text("Session Active")
                                .font(.rsBodyBold)
                                .foregroundColor(.rsAccent)
                            
                            Spacer()
                        }
                        
                        if showTimer {
                            HStack(spacing: 8) {
                                Image(systemName: "hourglass")
                                    .font(.system(size: 14))
                                    .foregroundColor(.rsAccent)
                                Text("Elapsed: \(formatDuration(from: clockIn))")
                                    .font(.rsSmallBold)
                                    .foregroundColor(.rsTextPrimary)
                            }
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                    .onAppear {
                        withAnimation(.easeInOut(duration: 0.5).delay(0.2)) {
                            showTimer = true
                        }
                    }
                } else {
                    // Ready to clock in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Ready to Clock In")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                Text("Your session is scheduled to begin at \(session.startTime). Tap below to clock in and start tracking your time.")
                                    .font(.rsSmall)
                                    .foregroundColor(.rsTextSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.rsAccent)
                        }
                        
                        HStack(spacing: 12) {
                            HStack(spacing: 6) {
                                Image(systemName: "info.circle")
                                    .font(.system(size: 12))
                                    .foregroundColor(.rsAccent)
                                Text("Remember to clock out when finished")
                                    .font(.rsSmall)
                                    .foregroundColor(.rsTextSecondary)
                            }
                        }
                        .padding(.top, 4)
                    }
                }
            }
            .padding(RSLayout.paddingCard)
            .background(Color.white)
        }
        .cornerRadius(RSLayout.cornerRadiusCard)
        .overlay(
            RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                .stroke(Color.rsAccent, lineWidth: 2)
        )
        .shadow(color: Color.rsAccent.opacity(0.4), radius: 16, x: 0, y: 8)
        .scaleEffect(showActiveSession ? 1.02 : 1.0)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: showActiveSession)
        .onTapGesture {
            onTap()
        }
    }
    
    private func calculateDuration(start: String, end: String) -> String {
        let startHour = extractHour(from: start)
        let endHour = extractHour(from: end)
        let duration = endHour - startHour
        
        if duration >= 1 {
            let minutes = (endHour - startHour) * 60
            if minutes >= 60 {
                let hours = minutes / 60
                let mins = minutes % 60
                return mins > 0 ? "\(hours)h \(mins)m" : "\(hours)h"
            }
            return "\(minutes)m"
        }
        return "1h"
    }
    
    private func extractHour(from timeString: String) -> Int {
        let components = timeString.replacingOccurrences(of: " AM", with: "").replacingOccurrences(of: " PM", with: "").split(separator: ":")
        if let hour = Int(components[0]) {
            if timeString.contains("PM") && hour != 12 {
                return hour + 12
            } else if timeString.contains("AM") && hour == 12 {
                return 0
            }
            return hour
        }
        return 9
    }
    
    private func formatDuration(from start: Date) -> String {
        let duration = Date().timeIntervalSince(start)
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// Skeleton loading card for Clock In/Out
struct ClockInOutSkeletonCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.rsTextSecondary.opacity(0.2))
                        .frame(width: 150, height: 20)
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.rsTextSecondary.opacity(0.15))
                        .frame(width: 200, height: 16)
                }
                
                Spacer()
                
                Circle()
                    .fill(Color.rsTextSecondary.opacity(0.2))
                    .frame(width: 40, height: 40)
            }
            
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.rsTextSecondary.opacity(0.1))
                .frame(height: 60)
        }
        .padding(RSLayout.paddingCard)
        .background(Color.white)
        .cornerRadius(RSLayout.cornerRadiusCard)
        .overlay(
            RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                .stroke(Color.rsBorder.opacity(0.5), lineWidth: 1)
        )
    }
}

// Standardized Session Card with accent bar
struct SessionCard: View {
    let session: RSSession
    let index: Int
    let hasAppeared: Bool
    let onTap: () -> Void
    let onLongPress: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: 0) {
            // Status accent bar
            Rectangle()
                .fill(session.status == "Completed" ? Color.rsSuccess.opacity(0.6) : Color.rsAccent.opacity(0.6))
                .frame(width: 4)
            
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.rsAccent)
                            
                            Text(session.clientName)
                                .font(.rsBodyBold)
                                .foregroundColor(.rsTextPrimary)
                        }
                        
                        HStack(spacing: 12) {
                            HStack(spacing: 6) {
                                Image(systemName: "clock.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.rsTextSecondary)
                                Text("\(session.startTime) - \(session.endTime)")
                                    .font(.rsSmall)
                                    .foregroundColor(.rsTextSecondary)
                            }
                            
                            Text("•")
                                .foregroundColor(.rsTextSecondary)
                            
                            Text("\(calculateDuration(start: session.startTime, end: session.endTime))")
                                .font(.rsSmall)
                                .foregroundColor(.rsTextSecondary)
                        }
                        
                        Button(action: {
                            // Open Maps
                            #if os(iOS)
                            if let url = URL(string: "maps://?q=\(session.location)") {
                                UIApplication.shared.open(url)
                            }
                            #endif
                        }) {
                            RSIconRow(icon: "mappin.circle.fill", text: session.location)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        if session.status == "Scheduled" {
                            Text("Session starts in \(timeUntilSession(session.startTime))")
                                .font(.rsSmall)
                                .foregroundColor(.rsAccent)
                                .padding(.top, 4)
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 8) {
                        RSPill(session.status, style: session.status == "Completed" ? .completed : .scheduled)
                            .transition(.opacity.combined(with: .scale))
                        
                        if session.status == "Scheduled" {
                            Button(action: {
                                HapticFeedback.light()
                                onTap()
                            }) {
                                HStack(spacing: 4) {
                                    Text("View")
                                        .font(.rsSmallBold)
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 10))
                                }
                                .foregroundColor(.rsAccent)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.rsAccentSoft)
                                .cornerRadius(8)
                                .scaleEffect(isPressed ? 0.96 : 1.0)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
            }
            .padding(RSLayout.paddingCard)
            .background(Color.white)
        }
        .cornerRadius(RSLayout.cornerRadiusCard)
        .overlay(
            RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                .stroke(session.status == "Scheduled" ? Color.rsAccent : Color.rsBorder, lineWidth: session.status == "Scheduled" ? 2 : 1)
        )
        .shadow(color: RSLayout.shadowColor, radius: RSLayout.shadowRadius, x: 0, y: RSLayout.shadowY)
        .padding(.horizontal, RSLayout.paddingScreen)
        .opacity(hasAppeared ? 1 : 0)
        .offset(y: hasAppeared ? 0 : 20)
        .animation(
            .spring(response: 0.5, dampingFraction: 0.8)
            .delay(Double(index) * 0.1),
            value: hasAppeared
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .onTapGesture {
            onTap()
        }
        .onLongPressGesture(minimumDuration: 0.5) {
            onLongPress()
        } onPressingChanged: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }
    }
    
    private func calculateDuration(start: String, end: String) -> String {
        let startHour = extractHour(from: start)
        let endHour = extractHour(from: end)
        let duration = endHour - startHour
        
        if duration >= 1 {
            let minutes = (endHour - startHour) * 60
            if minutes >= 60 {
                let hours = minutes / 60
                let mins = minutes % 60
                return mins > 0 ? "\(hours)h \(mins)m" : "\(hours)h"
            }
            return "\(minutes)m"
        }
        return "1h"
    }
    
    private func extractHour(from timeString: String) -> Int {
        let components = timeString.replacingOccurrences(of: " AM", with: "").replacingOccurrences(of: " PM", with: "").split(separator: ":")
        if let hour = Int(components[0]) {
            if timeString.contains("PM") && hour != 12 {
                return hour + 12
            } else if timeString.contains("AM") && hour == 12 {
                return 0
            }
            return hour
        }
        return 9
    }
    
    private func timeUntilSession(_ timeString: String) -> String {
        let hour = extractHour(from: timeString)
        let currentHour = Calendar.current.component(.hour, from: Date())
        let diff = hour - currentHour
        
        if diff <= 0 {
            return "now"
        } else if diff == 1 {
            return "1 hour"
        } else {
            return "\(diff) hours"
        }
    }
}

// Enhanced Clock In/Out sheet with animations
struct ClockInOutSheet: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    
    let session: Session
    let clientName: String
    @Binding var isClockedIn: Bool
    @Binding var clockInTime: Date?
    @Binding var showActiveSession: Bool
    let onClockIn: (String) -> Void
    let onClockOut: (SignaturePayload?, GuardianUnavailablePayload?) -> Void
    
    @State private var clockOutTime: Date?
    @State private var buttonPressed = false
    @State private var showCheckmark = false
    @State private var showSignatureCapture = false
    
    private let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.rsBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        // Header section
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Color.rsAccentSoft)
                                    .frame(width: 120, height: 120)
                                
                                if showCheckmark {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 60))
                                        .foregroundColor(.rsSuccess)
                                        .transition(.scale.combined(with: .opacity))
                                } else {
                                    Image(systemName: isClockedIn ? "clock.fill" : "clock.badge")
                                        .font(.system(size: 60))
                                        .foregroundColor(.rsAccent)
                                }
                            }
                            
                            VStack(spacing: 8) {
                                Text(isClockedIn ? "You're Clocked In" : "Ready to Clock In")
                                    .font(.rsLargeTitle)
                                    .foregroundColor(.rsTextPrimary)
                                
                                Text(isClockedIn ? "Your session is in progress" : "Start tracking your session time")
                                    .font(.rsBody)
                                    .foregroundColor(.rsTextSecondary)
                                    .multilineTextAlignment(.center)
                                
                                if let clockIn = clockInTime {
                                    VStack(spacing: 4) {
                                        Text("Clocked in at")
                                            .font(.rsSmall)
                                            .foregroundColor(.rsTextSecondary)
                                        
                                        Text(timeFormatter.string(from: clockIn))
                                            .font(.rsSectionHeader)
                                            .foregroundColor(.rsAccent)
                                    }
                                    .padding(.top, 8)
                                }
                            }
                        }
                        .padding(.top, 40)
                        
                        // Info card
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "info.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.rsAccent)
                                
                                Text("Session Information")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Client:")
                                        .font(.rsSmall)
                                        .foregroundColor(.rsTextSecondary)
                                    Spacer()
                                    Text("Alex Martinez")
                                        .font(.rsSmallBold)
                                        .foregroundColor(.rsTextPrimary)
                                }
                                
                                HStack {
                                    Text("Scheduled Time:")
                                        .font(.rsSmall)
                                        .foregroundColor(.rsTextSecondary)
                                    Spacer()
                                    Text("9:00 AM - 10:30 AM")
                                        .font(.rsSmallBold)
                                        .foregroundColor(.rsTextPrimary)
                                }
                                
                                HStack {
                                    Text("Location:")
                                        .font(.rsSmall)
                                        .foregroundColor(.rsTextSecondary)
                                    Spacer()
                                    Text("Home")
                                        .font(.rsSmallBold)
                                        .foregroundColor(.rsTextPrimary)
                                }
                                
                                if isClockedIn, let clockIn = clockInTime {
                                    Divider()
                                        .padding(.vertical, 4)
                                    
                                    HStack {
                                        Text("Session Duration:")
                                            .font(.rsSmall)
                                            .foregroundColor(.rsTextSecondary)
                                        Spacer()
                                        Text(formatDuration(from: clockIn))
                                            .font(.rsSmallBold)
                                            .foregroundColor(.rsAccent)
                                    }
                                }
                            }
                        }
                        .padding(RSLayout.paddingCard)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                                .stroke(Color.rsAccent, lineWidth: 2)
                        )
                        .cornerRadius(RSLayout.cornerRadiusCard)
                        .shadow(color: RSLayout.shadowColor, radius: RSLayout.shadowRadius, x: 0, y: RSLayout.shadowY)
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Action button with animations
                        if !isClockedIn {
                            VStack(spacing: 12) {
                                Button(action: {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                        buttonPressed = true
                                    }
                                    
                                    HapticFeedback.medium()
                                    
                                    // Call clock in service
                                    onClockIn(session.id)
                                    
                                    // Show visual feedback
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                            showCheckmark = true
                                        }
                                    }
                                }) {
                                    HStack {
                                        if showCheckmark {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 18, weight: .bold))
                                                .transition(.scale.combined(with: .opacity))
                                        } else {
                                            Image(systemName: "arrow.right")
                                                .font(.system(size: 18, weight: .bold))
                                        }
                                        
                                        Text("Clock In Now")
                                            .font(.rsBodyBold)
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color.rsAccent)
                                    .cornerRadius(RSLayout.cornerRadiusPill)
                                    .scaleEffect(buttonPressed ? 0.96 : 1.0)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .padding(.horizontal, RSLayout.paddingScreen)
                                
                                Text("You'll be able to clock out when your session is complete")
                                    .font(.rsSmall)
                                    .foregroundColor(.rsTextSecondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, RSLayout.paddingScreen)
                            }
                        } else {
                            VStack(spacing: 16) {
                                VStack(spacing: 8) {
                                    Button(action: {
                                        HapticFeedback.medium()
                                        // Show signature capture before clocking out
                                        showSignatureCapture = true
                                    }) {
                                        HStack {
                                            if showCheckmark {
                                                Image(systemName: "checkmark")
                                                    .font(.system(size: 18, weight: .bold))
                                                    .transition(.scale.combined(with: .opacity))
                                            } else {
                                                Image(systemName: "arrow.up")
                                                    .font(.system(size: 18, weight: .bold))
                                            }
                                            
                                            Text("Clock Out")
                                                .font(.rsBodyBold)
                                        }
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 56)
                                        .background(Color.rsSuccess)
                                        .cornerRadius(RSLayout.cornerRadiusPill)
                                        .scaleEffect(buttonPressed ? 0.96 : 1.0)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    .padding(.horizontal, RSLayout.paddingScreen)
                                    
                                    if let clockIn = clockInTime {
                                        VStack(spacing: 4) {
                                            Text("Session Duration")
                                                .font(.rsSmall)
                                                .foregroundColor(.rsTextSecondary)
                                            
                                            Text(formatDuration(from: clockIn))
                                                .font(.rsSectionHeader)
                                                .foregroundColor(.rsAccent)
                                        }
                                    }
                                }
                                
                                Text("Make sure you've completed all assessments before clocking out")
                                    .font(.rsSmall)
                                    .foregroundColor(.rsTextSecondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, RSLayout.paddingScreen)
                            }
                        }
                        
                        Spacer()
                            .frame(height: 40)
                    }
                }
            }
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
            .fullScreenCover(isPresented: $showSignatureCapture) {
                SignatureCaptureView(
                    session: session,
                    clientName: clientName,
                    onSave: { signature in
                        HapticFeedback.success()
                        showSignatureCapture = false
                        // Complete clock out with signature - sheet will dismiss after success
                        onClockOut(signature, nil)
                    },
                    onGuardianUnavailable: { payload in
                        HapticFeedback.light()
                        showSignatureCapture = false
                        // Complete clock out with guardian unavailable - sheet will dismiss after success
                        onClockOut(nil, payload)
                    },
                    onCancel: {
                        HapticFeedback.light()
                        showSignatureCapture = false
                    }
                )
                .environmentObject(appContainer)
                .environmentObject(appState)
            }
        }
    }
    
    private func formatDuration(from start: Date) -> String {
        let duration = Date().timeIntervalSince(start)
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}
