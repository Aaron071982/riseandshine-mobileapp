//
//  MockScheduleService.swift
//  RiseAndShine
//
//  Mock schedule service
//

import Foundation

class MockScheduleService: ScheduleServicing {
    private var sessions: [Session] = []
    
    init() {
        generateMockSessions()
    }
    
    private func generateMockSessions() {
        let calendar = Calendar.current
        let today = Date()
        let startOfMonth = calendar.dateInterval(of: .month, for: today)?.start ?? today
        let endOfMonth = calendar.dateInterval(of: .month, for: today)?.end ?? today
        
        let clients = [
            Client(id: "client-1", fullName: "Alex Martinez", initials: "AM", notes: nil),
            Client(id: "client-2", fullName: "Jordan Taylor", initials: "JT", notes: nil),
            Client(id: "client-3", fullName: "Casey Kim", initials: "CK", notes: nil)
        ]
        
        var generatedSessions: [Session] = []
        
        // First, create sessions from RSMockData to match IDs used in HomeView
        let mockData = RSMockData.shared
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "h:mm a"
        
        for rssession in mockData.todaySessions {
            let dateString = rssession.date.map { dateFormatter.string(from: $0) } ?? dateFormatter.string(from: today)
            
            // Parse time strings (e.g., "9:00 AM" -> "09:00")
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
            
            // Find client ID from name
            let clientId = clients.first(where: { $0.fullName == rssession.clientName })?.id ?? "client-1"
            
            let sessionStatus: SessionStatus = rssession.status == "Completed" ? .completed : rssession.status == "Canceled" ? .canceled : .scheduled
            
            var session = Session(
                id: rssession.id, // Use the same ID from RSSession
                clientId: clientId,
                date: dateString,
                startTime: startTimeString,
                endTime: endTimeString,
                locationName: rssession.location,
                address: "123 Main St, City, State 12345",
                status: sessionStatus,
                attendance: .unmarked,
                clockInAt: rssession.clockInAt != nil ? today : nil, // Approximate for mock
                clockOutAt: rssession.clockOutAt != nil ? today : nil // Approximate for mock
            )
            
            // Set signature status for completed sessions
            if session.status == .completed {
                session.signatureStatus = .required
            }
            
            generatedSessions.append(session)
        }
        
        // Add future sessions from RSMockData
        for rssession in mockData.futureSessions {
            guard let sessionDate = rssession.date else { continue }
            
            let dateString = dateFormatter.string(from: sessionDate)
            
            // Parse time strings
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
            
            let clientId = clients.first(where: { $0.fullName == rssession.clientName })?.id ?? "client-1"
            
            let session = Session(
                id: rssession.id,
                clientId: clientId,
                date: dateString,
                startTime: startTimeString,
                endTime: endTimeString,
                locationName: rssession.location,
                address: "123 Main St, City, State 12345",
                status: .scheduled,
                attendance: .unmarked,
                clockInAt: nil,
                clockOutAt: nil
            )
            
            generatedSessions.append(session)
        }
        
        // Also generate some additional random sessions for the month
        var currentDate = startOfMonth
        while currentDate < endOfMonth {
            let weekday = calendar.component(.weekday, from: currentDate)
            let shouldHaveSession = Bool.random() && (weekday != 1 && weekday != 7) || (weekday == 2 || weekday == 4)
            
            if shouldHaveSession && Bool.random() {
                let dateString = dateFormatter.string(from: currentDate)
                // Skip if we already have a session on this date
                if !generatedSessions.contains(where: { $0.date == dateString }) {
                    let client = clients.randomElement()!
                    let startHour = Int.random(in: 9...15)
                    let startMinute = [0, 30].randomElement()!
                    let duration = [60, 90, 120].randomElement()!
                    
                    let startTime = String(format: "%02d:%02d", startHour, startMinute)
                    let endHour = (startHour * 60 + startMinute + duration) / 60
                    let endMinute = (startHour * 60 + startMinute + duration) % 60
                    let endTime = String(format: "%02d:%02d", endHour, endMinute)
                    
                    var session = Session(
                        id: "session-\(UUID().uuidString)",
                        clientId: client.id,
                        date: dateString,
                        startTime: startTime,
                        endTime: endTime,
                        locationName: ["Home", "Center", "School"].randomElement()!,
                        address: "123 Main St, City, State 12345",
                        status: currentDate < today ? .completed : .scheduled,
                        attendance: .unmarked,
                        clockInAt: nil,
                        clockOutAt: nil
                    )
                    
                    if session.status == .completed {
                        session.signatureStatus = .required
                    }
                    
                    generatedSessions.append(session)
                }
            }
            
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? endOfMonth
        }
        
        self.sessions = generatedSessions
    }
    
    func fetchSessions(forMonth month: Date) async throws -> [Session] {
        try await Task.sleep(nanoseconds: 600_000_000) // 0.6 seconds
        
        let calendar = Calendar.current
        let monthInterval = calendar.dateInterval(of: .month, for: month)
        
        return sessions.filter { session in
            guard let sessionDate = session.dateValue,
                  let interval = monthInterval else { return false }
            return interval.contains(sessionDate)
        }
    }
    
    func fetchSessions(forDate date: Date) async throws -> [Session] {
        try await Task.sleep(nanoseconds: 400_000_000) // 0.4 seconds
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dateString = dateFormatter.string(from: date)
        
        return sessions.filter { $0.date == dateString }
    }
    
    func clockIn(sessionId: String) async throws -> Session {
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        guard let index = sessions.firstIndex(where: { $0.id == sessionId }) else {
            throw AppError.networkError("Session not found")
        }
        
        var session = sessions[index]
        session.clockInAt = Date()
        sessions[index] = session
        
        return session
    }
    
    func clockOut(sessionId: String, signature: SignaturePayload?, guardianUnavailable: GuardianUnavailablePayload?) async throws -> Session {
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        guard let index = sessions.firstIndex(where: { $0.id == sessionId }) else {
            throw AppError.networkError("Session not found")
        }
        
        var session = sessions[index]
        session.clockOutAt = Date()
        session.status = .completed
        session.attendance = .present // Auto-mark as present on clock out
        
        // Handle signature or guardian unavailable
        if let signature = signature {
            // Save signature image to storage
            do {
                let imagePath = try SignatureStorage.shared.saveSignature(
                    signature.imageData,
                    forSessionId: sessionId
                )
                session.signatureImageRef = imagePath
                session.signatureSignerName = signature.signerName
                session.signatureSignedAt = signature.signedAt
                session.signatureStatus = .signed
            } catch {
                // If storage fails, mark as required but continue
                session.signatureStatus = .required
            }
        } else if let unavailable = guardianUnavailable {
            // Guardian unavailable - record reason and note
            session.signatureStatus = .missing
            session.signatureMissingReason = unavailable.reason
            session.signatureMissingNote = unavailable.note
            session.signatureSignedAt = unavailable.recordedAt
        } else {
            // Neither signature nor unavailable payload - invalid state
            throw AppError.networkError("Signature or guardian unavailable information required")
        }
        
        sessions[index] = session
        
        return session
    }
    
    func markAttendance(sessionId: String, attendance: AttendanceStatus) async throws -> Session {
        try await Task.sleep(nanoseconds: 400_000_000) // 0.4 seconds
        
        guard let index = sessions.firstIndex(where: { $0.id == sessionId }) else {
            throw AppError.networkError("Session not found")
        }
        
        var session = sessions[index]
        session.attendance = attendance
        sessions[index] = session
        
        return session
    }
}

// Helper extension for DateFormatter
extension DateFormatter {
    func apply(_ block: (DateFormatter) -> Void) -> DateFormatter {
        block(self)
        return self
    }
}

