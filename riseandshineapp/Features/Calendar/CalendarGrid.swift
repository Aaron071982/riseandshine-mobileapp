//
//  CalendarGrid.swift
//  RiseAndShine
//
//  Custom calendar grid component
//

import SwiftUI

struct CalendarGrid: View {
    let month: Date
    let sessions: [Session]
    let onDateSelected: (Date) -> Void
    @State private var selectedDate: Date?
    
    private let calendar = Calendar.current
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    var body: some View {
        VStack(spacing: 0) {
            // Month header
            HStack {
                Text(monthTitle)
                    .font(.title2)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            
            // Weekday headers
            HStack(spacing: 0) {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(.captionBold)
                        .foregroundColor(.textSecondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
            
            // Calendar grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(calendarDays, id: \.self) { date in
                    if let date = date {
                        LegacyCalendarDayView(
                            date: date,
                            isToday: calendar.isDateInToday(date),
                            isSelected: selectedDate == date,
                            hasSessions: hasSessions(for: date),
                            hasCompleted: hasCompletedSessions(for: date),
                            isCurrentMonth: calendar.isDate(date, equalTo: month, toGranularity: .month)
                        ) {
                            selectedDate = date
                            onDateSelected(date)
                        }
                    } else {
                        Color.clear
                            .frame(height: 44)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }
    
    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: month)
    }
    
    private var weekdaySymbols: [String] {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return (0..<7).compactMap { day in
            guard let date = calendar.date(byAdding: .day, value: day, to: calendar.date(from: DateComponents(year: 2024, month: 1, day: 1)) ?? Date()) else {
                return nil
            }
            return formatter.string(from: date).prefix(1).uppercased()
        }
    }
    
    private var calendarDays: [Date?] {
        guard let firstDay = calendar.dateInterval(of: .month, for: month)?.start else {
            return []
        }
        
        let firstWeekday = calendar.component(.weekday, from: firstDay)
        let daysToSubtract = (firstWeekday - calendar.firstWeekday + 7) % 7
        
        guard let startDate = calendar.date(byAdding: .day, value: -daysToSubtract, to: firstDay) else {
            return []
        }
        
        var days: [Date?] = []
        var currentDate = startDate
        
        // Generate 42 days (6 weeks)
        for _ in 0..<42 {
            if calendar.isDate(currentDate, equalTo: month, toGranularity: .month) || 
               calendar.dateInterval(of: .month, for: month)?.contains(currentDate) == true {
                days.append(currentDate)
            } else {
                days.append(nil)
            }
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return days
    }
    
    private func hasSessions(for date: Date) -> Bool {
        let dateString = dateFormatter.string(from: date)
        return sessions.contains { $0.date == dateString }
    }
    
    private func hasCompletedSessions(for date: Date) -> Bool {
        let dateString = dateFormatter.string(from: date)
        return sessions.contains { session in
            session.date == dateString && (session.attendance == .present || session.isCompleted)
        }
    }
}

struct LegacyCalendarDayView: View {
    let date: Date
    let isToday: Bool
    let isSelected: Bool
    let hasSessions: Bool
    let hasCompleted: Bool
    let isCurrentMonth: Bool
    let onTap: () -> Void
    
    private var dayNumber: Int {
        Calendar.current.component(.day, from: date)
    }
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.riseOrange : Color.clear)
                    .frame(height: 44)
                
                // Day number
                VStack(spacing: 4) {
                    Text("\(dayNumber)")
                        .font(.bodySmall)
                        .foregroundColor(
                            isSelected ? .white :
                            isCurrentMonth ? .textPrimary : .textTertiary
                        )
                    
                    // Indicators
                    HStack(spacing: 2) {
                        if hasSessions {
                            Circle()
                                .fill(isSelected ? .white : .riseOrange)
                                .frame(width: 4, height: 4)
                        }
                        
                        if hasCompleted {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 8))
                                .foregroundColor(isSelected ? .white : .accentGreen)
                        }
                    }
                }
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isToday ? Color.riseOrange : Color.clear, lineWidth: 2)
        )
    }
}

