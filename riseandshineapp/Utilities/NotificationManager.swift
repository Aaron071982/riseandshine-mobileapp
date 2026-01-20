//
//  NotificationManager.swift
//  RiseAndShine
//
//  Local notifications manager for session and signature reminders
//

import Foundation
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()
    
    private let center = UNUserNotificationCenter.current()
    
    private init() {
        // Private initializer for singleton pattern
    }
    
    /// Request notification permission
    func requestPermission() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            print("Failed to request notification permission: \(error)")
            return false
        }
    }
    
    /// Schedule session notifications (10 min before, at start, at end)
    func scheduleSessionNotifications(for sessions: [Session]) async {
        // Cancel existing session notifications first
        for session in sessions {
            cancelNotifications(for: session.id)
        }
        
        let now = Date()
        let calendar = Calendar.current
        
        for session in sessions {
            guard let sessionDate = session.dateValue else { continue }
            
            // Parse start and end times
            guard let startTime = parseTime(session.startTime),
                  let endTime = parseTime(session.endTime) else { continue }
            
            // Combine date with time
            let startDate = calendar.date(bySettingHour: calendar.component(.hour, from: startTime),
                                         minute: calendar.component(.minute, from: startTime),
                                         second: 0,
                                         of: sessionDate)
            let endDate = calendar.date(bySettingHour: calendar.component(.hour, from: endTime),
                                       minute: calendar.component(.minute, from: endTime),
                                       second: 0,
                                       of: sessionDate)
            
            guard let sessionStart = startDate,
                  let sessionEnd = endDate,
                  sessionStart > now else { continue }
            
            // Get client name (simplified - in real app would fetch from service)
            let clientName = "your client" // TODO: Get actual client name
            
            // 1. Notification 10 minutes before session start
            if sessionStart > now.addingTimeInterval(600) {
                let reminderDate = sessionStart.addingTimeInterval(-600) // 10 minutes before
                scheduleNotification(
                    id: "\(session.id)-reminder",
                    title: "Session Starting Soon",
                    body: "Your session with \(clientName) starts in 10 minutes at \(session.locationName)",
                    date: reminderDate
                )
            }
            
            // 2. Notification at session start (clock in reminder)
            scheduleNotification(
                id: "\(session.id)-clockin",
                title: "Time to Clock In",
                body: "Your session with \(clientName) is starting now. Don't forget to clock in.",
                date: sessionStart
            )
            
            // 3. Notification at session end (clock out reminder)
            scheduleNotification(
                id: "\(session.id)-clockout",
                title: "Don't Forget to Clock Out",
                body: "Your session with \(clientName) has ended. Please clock out and collect guardian signature.",
                date: sessionEnd
            )
        }
    }
    
    /// Schedule signature reminder notifications (15 min after, 2 hours after)
    func scheduleSignatureReminder(for session: Session) async {
        guard let clockOutAt = session.clockOutAt,
              session.signatureStatus != .signed else { return }
        
        let clientName = "your client" // TODO: Get actual client name
        
        // 15 minutes after clock out
        let reminder1Date = clockOutAt.addingTimeInterval(900) // 15 minutes
        if reminder1Date > Date() {
            scheduleNotification(
                id: "\(session.id)-signature-15min",
                title: "Signature Required",
                body: "Please collect guardian signature for your session with \(clientName).",
                date: reminder1Date
            )
        }
        
        // 2 hours after clock out
        let reminder2Date = clockOutAt.addingTimeInterval(7200) // 2 hours
        if reminder2Date > Date() {
            scheduleNotification(
                id: "\(session.id)-signature-2hr",
                title: "Signature Still Needed",
                body: "Your session with \(clientName) still requires guardian signature.",
                date: reminder2Date
            )
        }
    }
    
    /// Cancel all notifications for a specific session
    func cancelNotifications(for sessionId: String) {
        let identifiers = [
            "\(sessionId)-reminder",
            "\(sessionId)-clockin",
            "\(sessionId)-clockout",
            "\(sessionId)-signature-15min",
            "\(sessionId)-signature-2hr"
        ]
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
        center.removeDeliveredNotifications(withIdentifiers: identifiers)
    }
    
    /// Clear all notifications
    func clearAllNotifications() {
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }
    
    /// Schedule a single notification
    private func scheduleNotification(id: String, title: String, body: String, date: Date) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.badge = 1
        
        // Create date components for scheduling
        let dateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("Failed to schedule notification: \(error)")
            }
        }
    }
    
    /// Parse time string (HH:mm) to Date
    private func parseTime(_ timeString: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.date(from: timeString)
    }
}

