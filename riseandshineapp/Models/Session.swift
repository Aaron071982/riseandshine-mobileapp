//
//  Session.swift
//  RiseAndShine
//
//  Session model
//

import Foundation

struct Session: Codable, Identifiable {
    let id: String
    let clientId: String
    let date: String // yyyy-mm-dd format
    let startTime: String // HH:mm format
    let endTime: String // HH:mm format
    let locationName: String
    let address: String
    var status: SessionStatus
    var attendance: AttendanceStatus
    var clockInAt: Date?
    var clockOutAt: Date?
    var signatureStatus: SignatureStatus = .none
    var signatureImageRef: String? // Local file path or base64
    var signatureSignerName: String?
    var signatureSignedAt: Date?
    var signatureMissingReason: String?
    var signatureMissingNote: String?
    
    var dateValue: Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: date)
    }
    
    var isToday: Bool {
        guard let sessionDate = dateValue else { return false }
        return Calendar.current.isDateInToday(sessionDate)
    }
    
    var canClockIn: Bool {
        guard isToday else { return false }
        return clockInAt == nil
    }
    
    var canClockOut: Bool {
        guard isToday else { return false }
        return clockInAt != nil && clockOutAt == nil
    }
    
    var isCompleted: Bool {
        return clockOutAt != nil
    }
    
    var needsSignature: Bool {
        return isCompleted && signatureStatus != .signed
    }
}

enum SessionStatus: String, Codable {
    case scheduled
    case completed
    case canceled
}

enum AttendanceStatus: String, Codable {
    case present
    case absent
    case unmarked
}

