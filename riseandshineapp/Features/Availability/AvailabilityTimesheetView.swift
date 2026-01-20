//
//  AvailabilityTimesheetView.swift
//  RiseAndShine
//
//  Weekly availability timesheet for requesting more hours
//

import SwiftUI

struct AvailabilityTimesheetView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var appContainer: AppContainer
    
    let selectedDate: Date?
    @State private var weekStartDate: Date
    @State private var availabilityBlocks: [AvailabilityBlock] = []
    @State private var preferredAreas: String = ""
    @State private var preferredZipCodes: String = ""
    @State private var isSubmitting = false
    @State private var showSuccess = false
    
    // Weekday labels
    private let weekdays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    
    // Time slots (2PM-9PM for weekdays, 9AM-6PM for weekends)
    private let weekdayTimeSlots: [(String, String)] = [
        ("14:00", "15:00"), ("15:00", "16:00"), ("16:00", "17:00"),
        ("17:00", "18:00"), ("18:00", "19:00"), ("19:00", "20:00"), ("20:00", "21:00")
    ]
    
    private let weekendTimeSlots: [(String, String)] = [
        ("09:00", "10:00"), ("10:00", "11:00"), ("11:00", "12:00"),
        ("12:00", "13:00"), ("13:00", "14:00"), ("14:00", "15:00"),
        ("15:00", "16:00"), ("16:00", "17:00"), ("17:00", "18:00")
    ]
    
    init(selectedDate: Date? = nil) {
        self.selectedDate = selectedDate
        let calendar = Calendar.current
        let today = selectedDate ?? Date()
        // Get Monday of the week containing the selected date
        let weekday = calendar.component(.weekday, from: today)
        let daysToMonday = (weekday == 1 ? -6 : 2 - weekday) // Convert Sunday=1 to Monday offset
        self._weekStartDate = State(initialValue: calendar.date(byAdding: .day, value: daysToMonday, to: today) ?? today)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Week picker
                    HStack {
                        Button(action: {
                            HapticFeedback.light()
                            withAnimation {
                                weekStartDate = Calendar.current.date(byAdding: .day, value: -7, to: weekStartDate) ?? weekStartDate
                                updateBlocks()
                            }
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.rsAccent)
                                .frame(width: 40, height: 40)
                                .background(Color.rsAccentSoft)
                                .cornerRadius(10)
                        }
                        
                        Spacer()
                        
                        VStack(spacing: 4) {
                            Text(weekRangeString)
                                .font(.rsSectionHeader)
                                .foregroundColor(.rsTextPrimary)
                            
                            Text("Tap blocks to mark availability")
                                .font(.rsSmall)
                                .foregroundColor(.rsTextSecondary)
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            HapticFeedback.light()
                            withAnimation {
                                weekStartDate = Calendar.current.date(byAdding: .day, value: 7, to: weekStartDate) ?? weekStartDate
                                updateBlocks()
                            }
                        }) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.rsAccent)
                                .frame(width: 40, height: 40)
                                .background(Color.rsAccentSoft)
                                .cornerRadius(10)
                        }
                        
                        Button(action: {
                            HapticFeedback.light()
                            let calendar = Calendar.current
                            let today = Date()
                            let weekday = calendar.component(.weekday, from: today)
                            let daysToMonday = (weekday == 1 ? -6 : 2 - weekday)
                            withAnimation {
                                weekStartDate = calendar.date(byAdding: .day, value: daysToMonday, to: today) ?? today
                                updateBlocks()
                            }
                        }) {
                            Text("Today")
                                .font(.rsSmallBold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Color.rsAccent)
                                .cornerRadius(RSLayout.cornerRadiusPill)
                        }
                    }
                    .padding(.horizontal, RSLayout.paddingScreen)
                    .padding(.top, 8)
                    
                    // Weekly grid
                    RSCard {
                        VStack(spacing: 12) {
                            // Weekday headers
                            HStack(spacing: 8) {
                                Text("Time")
                                    .font(.rsSmallBold)
                                    .foregroundColor(.rsTextSecondary)
                                    .frame(width: 60, alignment: .leading)
                                
                                ForEach(1..<8) { weekday in // 1 = Sunday, 7 = Saturday
                                    Text(weekdays[weekday - 1])
                                        .font(.rsSmallBold)
                                        .foregroundColor(.rsTextPrimary)
                                        .frame(maxWidth: .infinity)
                                }
                            }
                            .padding(.bottom, 8)
                            
                            Divider()
                                .background(Color.rsBorder)
                            
                            // Time slots grid
                            ForEach(0..<max(weekdayTimeSlots.count, weekendTimeSlots.count), id: \.self) { slotIndex in
                                HStack(spacing: 8) {
                                    // Time label
                                    if slotIndex < weekdayTimeSlots.count {
                                        Text(formatTimeSlot(weekdayTimeSlots[slotIndex].0))
                                            .font(.rsSmall)
                                            .foregroundColor(.rsTextSecondary)
                                            .frame(width: 60, alignment: .leading)
                                    } else {
                                        Text("")
                                            .frame(width: 60)
                                    }
                                    
                                    // Weekday blocks (Mon-Fri)
                                    ForEach(2..<7) { weekday in // Monday=2, Friday=6
                                        AvailabilityTimeBlock(
                                            block: getBlock(for: weekday, slotIndex: slotIndex, isWeekend: false),
                                            onTap: {
                                                toggleBlock(weekday: weekday, slotIndex: slotIndex, isWeekend: false)
                                            }
                                        )
                                    }
                                    
                                    // Weekend blocks (Sat-Sun)
                                    ForEach([1, 7], id: \.self) { weekday in // Sunday=1, Saturday=7
                                        AvailabilityTimeBlock(
                                            block: getBlock(for: weekday, slotIndex: slotIndex, isWeekend: true),
                                            onTap: {
                                                toggleBlock(weekday: weekday, slotIndex: slotIndex, isWeekend: true)
                                            }
                                        )
                                    }
                                }
                                
                                if slotIndex < max(weekdayTimeSlots.count, weekendTimeSlots.count) - 1 {
                                    Divider()
                                        .background(Color.rsBorder.opacity(0.5))
                                }
                            }
                        }
                        .padding(RSLayout.paddingCard)
                    }
                    .padding(.horizontal, RSLayout.paddingScreen)
                    
                    // Preferred areas section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Preferred Areas (Optional)")
                            .font(.rsBodyBold)
                            .foregroundColor(.rsTextPrimary)
                            .padding(.horizontal, RSLayout.paddingScreen)
                        
                        TextField("e.g., Downtown, North Side", text: $preferredAreas)
                            .font(.rsBody)
                            .foregroundColor(.rsTextPrimary)
                            .padding(RSLayout.paddingCard)
                            .background(Color.rsCard)
                            .cornerRadius(RSLayout.cornerRadiusCard)
                            .overlay(
                                RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                                    .stroke(Color.rsBorder, lineWidth: 1)
                            )
                            .padding(.horizontal, RSLayout.paddingScreen)
                    }
                    
                    // Preferred zip codes section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Preferred Zip Codes (Optional)")
                            .font(.rsBodyBold)
                            .foregroundColor(.rsTextPrimary)
                            .padding(.horizontal, RSLayout.paddingScreen)
                        
                        TextField("e.g., 12345, 67890", text: $preferredZipCodes)
                            .font(.rsBody)
                            .foregroundColor(.rsTextPrimary)
                            .padding(RSLayout.paddingCard)
                            .background(Color.rsCard)
                            .cornerRadius(RSLayout.cornerRadiusCard)
                            .overlay(
                                RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                                    .stroke(Color.rsBorder, lineWidth: 1)
                            )
                            .padding(.horizontal, RSLayout.paddingScreen)
                    }
                }
                .padding(.bottom, 100)
            }
            .background(Color.rsBackground)
            .navigationTitle("Request More Hours")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        HapticFeedback.light()
                        dismiss()
                    }
                    .foregroundColor(.rsTextSecondary)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Submit") {
                        submitRequest()
                    }
                    .foregroundColor(.rsAccent)
                    .disabled(isSubmitting || !hasSelectedBlocks)
                    .opacity(hasSelectedBlocks ? 1.0 : 0.5)
                }
                #else
                ToolbarItem(placement: .automatic) {
                    Button("Cancel") {
                        HapticFeedback.light()
                        dismiss()
                    }
                    .foregroundColor(.rsTextSecondary)
                }
                #endif
            }
            .onAppear {
                updateBlocks()
            }
            .alert("Request Submitted", isPresented: $showSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Your availability request has been submitted successfully.")
            }
            .safeAreaInset(edge: .bottom) {
                if !hasSelectedBlocks {
                    Text("Select at least one time block to submit")
                        .font(.rsSmall)
                        .foregroundColor(.rsTextSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.rsCard)
                }
            }
        }
    }
    
    private var weekRangeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let calendar = Calendar.current
        let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStartDate) ?? weekStartDate
        return "\(formatter.string(from: weekStartDate)) - \(formatter.string(from: weekEnd))"
    }
    
    private var hasSelectedBlocks: Bool {
        availabilityBlocks.contains { $0.isSelected }
    }
    
    private func updateBlocks() {
        var newBlocks: [AvailabilityBlock] = []
        
        // Create blocks for each weekday and time slot
        for weekday in 1...7 {
            let timeSlots = (weekday == 1 || weekday == 7) ? weekendTimeSlots : weekdayTimeSlots
            
            for (_, (start, end)) in timeSlots.enumerated() {
                // Check if this block already exists
                if let existing = availabilityBlocks.first(where: {
                    $0.weekday == weekday && $0.startTime == start && $0.endTime == end
                }) {
                    newBlocks.append(existing)
                } else {
                    // Default: pre-select 2PM-9PM blocks for weekdays
                    let isSelected = (weekday >= 2 && weekday <= 6) && start >= "14:00" && end <= "21:00"
                    
                    let block = AvailabilityBlock(
                        weekday: weekday,
                        startTime: start,
                        endTime: end,
                        isSelected: isSelected
                    )
                    newBlocks.append(block)
                }
            }
        }
        
        availabilityBlocks = newBlocks
    }
    
    private func getBlock(for weekday: Int, slotIndex: Int, isWeekend: Bool) -> AvailabilityBlock? {
        let timeSlots = isWeekend ? weekendTimeSlots : weekdayTimeSlots
        guard slotIndex < timeSlots.count else { return nil }
        
        let (start, end) = timeSlots[slotIndex]
        return availabilityBlocks.first { block in
            block.weekday == weekday && block.startTime == start && block.endTime == end
        }
    }
    
    private func toggleBlock(weekday: Int, slotIndex: Int, isWeekend: Bool) {
        let timeSlots = isWeekend ? weekendTimeSlots : weekdayTimeSlots
        guard slotIndex < timeSlots.count else { return }
        
        let (start, end) = timeSlots[slotIndex]
        
        if let index = availabilityBlocks.firstIndex(where: {
            $0.weekday == weekday && $0.startTime == start && $0.endTime == end
        }) {
            HapticFeedback.light()
            var block = availabilityBlocks[index]
            block.isSelected.toggle()
            availabilityBlocks[index] = block
        }
    }
    
    private func formatTimeSlot(_ timeString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        if let date = formatter.date(from: timeString) {
            formatter.dateFormat = "h:mm a"
            return formatter.string(from: date)
        }
        
        return timeString
    }
    
    private func submitRequest() {
        guard hasSelectedBlocks else { return }
        
        isSubmitting = true
        HapticFeedback.medium()
        
        let selectedBlocks = availabilityBlocks.filter { $0.isSelected }
        let zipCodes = preferredZipCodes.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        let request = AvailabilityRequest(
            userId: appState.currentUser?.id ?? "user-1",
            weekStartDate: weekStartDate,
            blocks: selectedBlocks,
            preferredAreas: preferredAreas.isEmpty ? nil : preferredAreas,
            preferredZipCodes: zipCodes.isEmpty ? nil : zipCodes
        )
        
        Task {
            do {
                _ = try await appContainer.availabilityService.submitAvailabilityRequest(request)
                
                await MainActor.run {
                    isSubmitting = false
                    HapticFeedback.success()
                    showSuccess = true
                }
            } catch {
                await MainActor.run {
                    isSubmitting = false
                    // Handle error
                }
            }
        }
    }
}

// Availability Time Block component
struct AvailabilityTimeBlock: View {
    let block: AvailabilityBlock?
    let onTap: () -> Void
    
    var body: some View {
        Button(action: {
            HapticFeedback.light()
            onTap()
        }) {
            RoundedRectangle(cornerRadius: 8)
                .fill(block?.isSelected == true ? Color.rsAccent : Color.rsBackground)
                .frame(height: 36)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(
                            block?.isSelected == true ? Color.rsAccent : Color.rsBorder,
                            lineWidth: block?.isSelected == true ? 2 : 1
                        )
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

