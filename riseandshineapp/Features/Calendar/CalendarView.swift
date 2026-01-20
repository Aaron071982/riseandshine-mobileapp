//
//  CalendarView.swift
//  RiseAndShine
//
//  Calendar month view - enhanced with animations and interactions
//

import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var appContainer: AppContainer
    @State private var currentDate = Date()
    @State private var selectedDate: Date?
    @State private var showDayDetail = false
    @State private var sheetOffset: CGFloat = 0
    @State private var isDragging = false
    @State private var allSessions: [Session] = []
    @State private var isLoading = false
    
    private let calendar = Calendar.current
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()
    
    var body: some View {
        NavigationStack {
            ZStack {
                // White background
                Color.white
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Orange top bar with branding
                    RSTopBar()
                    
            ScrollView {
                VStack(spacing: 24) {
                            // Header with month navigation
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 16) {
                                        // Previous month chevron
                                        Button(action: {
                                            HapticFeedback.light()
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                                                currentDate = calendar.date(byAdding: .month, value: -1, to: currentDate) ?? currentDate
                                            }
                                        }) {
                                            Image(systemName: "chevron.left")
                                                .font(.system(size: 16, weight: .semibold))
                                                .foregroundColor(.rsAccent)
                                                .frame(width: 32, height: 32)
                                                .background(Color.rsAccentSoft)
                                                .clipShape(Circle())
                                        }
                                        
                                        Text(dateFormatter.string(from: currentDate))
                                            .font(.rsLargeTitle)
                                            .foregroundColor(.rsTextPrimary)
                                        
                                        // Next month chevron
                                        Button(action: {
                                            HapticFeedback.light()
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                                                currentDate = calendar.date(byAdding: .month, value: 1, to: currentDate) ?? currentDate
                                            }
                                        }) {
                                            Image(systemName: "chevron.right")
                                                .font(.system(size: 16, weight: .semibold))
                                                .foregroundColor(.rsAccent)
                                                .frame(width: 32, height: 32)
                                                .background(Color.rsAccentSoft)
                                                .clipShape(Circle())
                                        }
                                    }
                                }
                                
                                Spacer()
                                
                                // Today button
                            Button(action: {
                                    HapticFeedback.light()
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                                        currentDate = Date()
                                        selectedDate = Date()
                                    }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                                            showDayDetail = true
                                        }
                                    }
                            }) {
                                Text("Today")
                                        .font(.rsBodyBold)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 10)
                                        .background(Color.rsAccent)
                                        .cornerRadius(RSLayout.cornerRadiusPill)
                                }
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                            .padding(.top, 20)
                            
                            // Calendar grid - white card with orange accents
                            VStack(spacing: 0) {
                                // Weekday headers
                                HStack(spacing: 0) {
                                    ForEach(["M", "T", "W", "T", "F", "S", "S"], id: \.self) { day in
                                        Text(day)
                                            .font(.rsSmallBold)
                                            .foregroundColor(.rsTextSecondary)
                                            .frame(maxWidth: .infinity)
                                    }
                                }
                                .padding(.vertical, 16)
                                .padding(.horizontal, RSLayout.paddingScreen)
                                
                                // Calendar days
                                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 12) {
                                    ForEach(calendarDays, id: \.self) { date in
                                        if let date = date {
                                            CalendarDayView(
                                                date: date,
                                                isSelected: calendar.isDate(date, inSameDayAs: selectedDate ?? Date()),
                                                isToday: calendar.isDateInToday(date),
                                                hasScheduled: hasScheduledSessions(on: date),
                                                hasCompleted: hasCompletedSessions(on: date),
                                                sessionCount: sessionCount(on: date),
                                                isCurrentMonth: calendar.isDate(date, equalTo: currentDate, toGranularity: .month)
                                            )
                                            .onTapGesture {
                                                HapticFeedback.light()
                                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                    selectedDate = date
                                                    showDayDetail = true
                                                }
                                            }
                                        } else {
                                            Color.clear
                                                .frame(height: 50)
                                        }
                                    }
                                }
                                .padding(.horizontal, RSLayout.paddingScreen)
                                .padding(.bottom, 20)
                            }
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                                    .stroke(Color.rsAccent, lineWidth: 2)
                            )
                            .cornerRadius(RSLayout.cornerRadiusCard)
                            .shadow(color: RSLayout.shadowColor, radius: RSLayout.shadowRadius, x: 0, y: RSLayout.shadowY)
                            .padding(.horizontal, RSLayout.paddingScreen)
                        }
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showDayDetail) {
                if let selectedDate = selectedDate {
                    CalendarDayDetailSheet(
                        date: selectedDate,
                        onDismiss: {
                            showDayDetail = false
                        }
                    )
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                }
            }
            .onAppear {
                loadSessions()
                // Auto-scroll to today and open if has sessions
                if hasSessions(on: Date()) {
                    selectedDate = Date()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        showDayDetail = true
                    }
                }
            }
            .onChange(of: currentDate) { _ in
                loadSessions()
            }
        }
    }
    
    private var calendarDays: [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentDate),
              let monthFirstWeek = calendar.dateInterval(of: .weekOfYear, for: monthInterval.start),
              let monthLastWeek = calendar.dateInterval(of: .weekOfYear, for: monthInterval.end - 1) else {
            return []
        }
        
        var days: [Date?] = []
        var currentDate = monthFirstWeek.start
        
        while currentDate < monthLastWeek.end {
            if calendar.isDate(currentDate, equalTo: monthInterval.start, toGranularity: .month) {
                days.append(currentDate)
            } else {
                days.append(nil)
            }
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return days
    }
    
    private func hasSessions(on date: Date) -> Bool {
        return !sessionsForDate(date).isEmpty
    }
    
    private func hasScheduledSessions(on date: Date) -> Bool {
        return sessionsForDate(date).contains { $0.status == .scheduled }
    }
    
    private func hasCompletedSessions(on date: Date) -> Bool {
        return sessionsForDate(date).contains { $0.status == .completed }
    }
    
    private func sessionCount(on date: Date) -> Int {
        return sessionsForDate(date).count
    }
    
    private func sessionsForDate(_ date: Date) -> [Session] {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dateString = dateFormatter.string(from: date)
        return allSessions.filter { $0.date == dateString }
    }
    
    private func loadSessions() {
        isLoading = true
        Task {
            do {
                // Load sessions for the current month
                let sessions = try await appContainer.scheduleService.fetchSessions(forMonth: currentDate)
                await MainActor.run {
                    allSessions = sessions
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                }
            }
        }
    }
}

// Enhanced Calendar Day View with semantic dots
struct CalendarDayView: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let hasScheduled: Bool
    let hasCompleted: Bool
    let sessionCount: Int
    let isCurrentMonth: Bool
    
    private let calendar = Calendar.current
    @State private var isPressed = false
    
    var body: some View {
        VStack(spacing: 8) {
            // Day number
            ZStack {
                if isToday && !isSelected {
                    // Today gets orange ring
                    Circle()
                        .stroke(Color.rsAccent, lineWidth: 2)
                        .frame(width: 44, height: 44)
                } else if isSelected {
                    // Selected day gets filled orange
                    Circle()
                        .fill(Color.rsAccent)
                        .frame(width: 44, height: 44)
                }
                
                Text("\(calendar.component(.day, from: date))")
                    .font(.rsBody)
                    .foregroundColor(isSelected ? .white : (isCurrentMonth ? .rsTextPrimary : .rsTextSecondary.opacity(0.3)))
            }
            .scaleEffect(isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
            
            // Semantic dots
            HStack(spacing: 4) {
                if hasScheduled {
                    Circle()
                        .fill(Color.rsAccent)
                        .frame(width: 6, height: 6)
                }
                if hasCompleted {
                    Circle()
                        .fill(Color.rsSuccess)
                        .frame(width: 6, height: 6)
                }
                if sessionCount > 2 {
                    Circle()
                        .fill(Color.rsTextSecondary.opacity(0.5))
                        .frame(width: 6, height: 6)
                }
            }
            .frame(height: 6)
        }
        .frame(height: 70)
        .opacity(isCurrentMonth ? 1.0 : 0.3)
        .onLongPressGesture(minimumDuration: 0) {
            // Handle long press if needed
        } onPressingChanged: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }
    }
}

// Removed duplicate CalendarDayDetailSheet - see CalendarDayDetailSheet.swift
// Removed duplicate CalendarSession and ExpandableSessionCard - not used
