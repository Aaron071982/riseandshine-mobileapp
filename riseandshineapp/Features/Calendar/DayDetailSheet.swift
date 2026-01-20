//
//  DayDetailSheet.swift
//  RiseAndShine
//
//  Day detail bottom sheet
//

import SwiftUI

struct DayDetailSheet: View {
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    
    let date: Date
    @Binding var sessions: [Session]
    @State private var clients: [String: Client] = [:]
    @State private var showAvailabilityTimesheet = false
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: date)
    }
    
    // Calculate hours summary
    private var scheduledHours: Double {
        sessions.reduce(0) { total, session in
            total + durationInHours(from: session.startTime, to: session.endTime)
        }
    }
    
    private var completedHours: Double {
        sessions.filter { $0.status == .completed }
            .reduce(0) { total, session in
                total + durationInHours(from: session.startTime, to: session.endTime)
            }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Date header
                    Text(formattedDate)
                        .font(.rsLargeTitle)
                        .foregroundColor(.rsTextPrimary)
                        .padding(.top, 8)
                    
                    // Hours summary card
                    if !sessions.isEmpty {
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Hours Summary")
                                    .font(.rsSectionHeader)
                                    .foregroundColor(.rsTextPrimary)
                                
                                HStack(spacing: 24) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Scheduled")
                                            .font(.rsSmall)
                                            .foregroundColor(.rsTextSecondary)
                                        
                                        Text("\(formatHours(scheduledHours))")
                                            .font(.rsSectionHeader)
                                            .foregroundColor(.rsTextPrimary)
                                    }
                                    
                                    Divider()
                                        .frame(height: 40)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Completed")
                                            .font(.rsSmall)
                                            .foregroundColor(.rsTextSecondary)
                                        
                                        Text("\(formatHours(completedHours))")
                                            .font(.rsSectionHeader)
                                            .foregroundColor(.rsSuccess)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                    }
                    
                    if sessions.isEmpty {
                        VStack(spacing: 20) {
                            Image(systemName: "calendar.badge.plus")
                                .font(.system(size: 50))
                                .foregroundColor(.rsTextSecondary.opacity(0.5))
                            
                            Text("No sessions scheduled")
                                .font(.rsSectionHeader)
                                .foregroundColor(.rsTextPrimary)
                            
                            Text("Request more hours for this day")
                                .font(.rsBody)
                                .foregroundColor(.rsTextSecondary)
                                .multilineTextAlignment(.center)
                            
                            RSPrimaryButton("Request More Hours") {
                                HapticFeedback.medium()
                                showAvailabilityTimesheet = true
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                            .padding(.top, 12)
                        }
                        .padding(.vertical, 60)
                    } else {
                        // Sessions list
                        VStack(alignment: .leading, spacing: 16) {
                            ForEach(sessions) { session in
                                let clientName = clients[session.clientId]?.fullName ?? "Client"
                                SessionDetailCard(session: session, clientName: clientName)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                    }
                }
            }
            .background(Color.rsBackground)
            .navigationTitle("Sessions")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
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
            .onAppear {
                loadClients()
            }
            .sheet(isPresented: $showAvailabilityTimesheet) {
                AvailabilityTimesheetView(selectedDate: date)
            }
        }
    }
    
    private func durationInHours(from startTime: String, to endTime: String) -> Double {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        guard let start = formatter.date(from: startTime),
              let end = formatter.date(from: endTime) else {
            return 0
        }
        
        let duration = end.timeIntervalSince(start)
        return duration / 3600.0 // Convert seconds to hours
    }
    
    private func formatHours(_ hours: Double) -> String {
        let wholeHours = Int(hours)
        let minutes = Int((hours - Double(wholeHours)) * 60)
        
        if minutes > 0 {
            return "\(wholeHours)h \(minutes)m"
        } else {
            return "\(wholeHours)h"
        }
    }
    
    private func loadClients() {
        clients = [
            "client-1": Client(id: "client-1", fullName: "Alex Martinez", initials: "AM", notes: nil),
            "client-2": Client(id: "client-2", fullName: "Jordan Taylor", initials: "JT", notes: nil),
            "client-3": Client(id: "client-3", fullName: "Casey Kim", initials: "CK", notes: nil)
        ]
    }
}

// Session Detail Card
struct SessionDetailCard: View {
    let session: Session
    let clientName: String
    
    var body: some View {
        RSCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(clientName)
                            .font(.rsBodyBold)
                            .foregroundColor(.rsTextPrimary)
                        
                        Text("\(formatTimeDisplay(session.startTime)) - \(formatTimeDisplay(session.endTime))")
                            .font(.rsSmall)
                            .foregroundColor(.rsTextSecondary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 8) {
                        RSPill(
                            session.status.rawValue.capitalized,
                            style: session.status == .completed ? .completed : .scheduled
                        )
                        
                        if session.needsSignature {
                            RSPill("Signature Needed", style: .error)
                        }
                    }
                }
                
                HStack(spacing: 8) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.rsAccent)
                    
                    Text(session.locationName)
                        .font(.rsSmall)
                        .foregroundColor(.rsTextSecondary)
                }
                
                if let clockInAt = session.clockInAt {
                    Divider()
                        .background(Color.rsBorder)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Clocked in: \(formatTime(clockInAt))")
                            .font(.rsSmall)
                            .foregroundColor(.rsTextSecondary)
                        
                        if let clockOutAt = session.clockOutAt {
                            Text("Clocked out: \(formatTime(clockOutAt))")
                                .font(.rsSmall)
                                .foregroundColor(.rsTextSecondary)
                        }
                    }
                }
            }
        }
    }
    
    private func formatTimeDisplay(_ timeString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        if let date = formatter.date(from: timeString) {
            formatter.dateFormat = "h:mm a"
            return formatter.string(from: date)
        }
        
        return timeString
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

