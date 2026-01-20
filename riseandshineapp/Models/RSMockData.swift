//
//  RSMockData.swift
//  RiseAndShine
//
//  Mock data for Rise & Shine app - RESET for demo
//

import Foundation

struct RSSession: Identifiable, Hashable {
    let id: String
    let clientName: String
    let startTime: String
    let endTime: String
    let location: String
    let status: String
    let clockInAt: String?
    let clockOutAt: String?
    let date: Date? // Add date for future sessions
}

struct RSAssessmentTemplate: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let questionCount: Int
    let type: AssessmentType
}

enum AssessmentType: String, Codable, Hashable {
    case sessionProgress
    case behavioral
    case abcIncident
    case skillAcquisition
    case preferenceAssessment
    case sessionNote
    case safetyIncident
}

class RSMockData {
    static let shared = RSMockData()
    
    private let calendar = Calendar.current
    
    // Today's sessions
    let todaySessions: [RSSession] = [
        RSSession(
            id: "1",
            clientName: "Alex Martinez",
            startTime: "9:00 AM",
            endTime: "10:30 AM",
            location: "Home",
            status: "Scheduled",
            clockInAt: nil,
            clockOutAt: nil,
            date: Date()
        ),
        RSSession(
            id: "2",
            clientName: "Jordan Taylor",
            startTime: "2:00 PM",
            endTime: "3:30 PM",
            location: "Home",
            status: "Completed",
            clockInAt: "2:00 PM",
            clockOutAt: "3:30 PM",
            date: Date()
        ),
        RSSession(
            id: "3",
            clientName: "Casey Kim",
            startTime: "4:00 PM",
            endTime: "5:30 PM",
            location: "Center",
            status: "Scheduled",
            clockInAt: nil,
            clockOutAt: nil,
            date: Date()
        )
    ]
    
    // Future sessions (next 7 days)
    var futureSessions: [RSSession] {
        var sessions: [RSSession] = []
        let today = Date()
        
        for dayOffset in 1...7 {
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: today) else { continue }
            
            // Add sessions for certain days
            if dayOffset % 2 == 0 {
                sessions.append(RSSession(
                    id: "future-\(dayOffset)-1",
                    clientName: "Alex Martinez",
                    startTime: "9:00 AM",
                    endTime: "10:30 AM",
                    location: "Home",
                    status: "Scheduled",
                    clockInAt: nil,
                    clockOutAt: nil,
                    date: date
                ))
            }
            
            if dayOffset % 3 == 0 {
                sessions.append(RSSession(
                    id: "future-\(dayOffset)-2",
                    clientName: "Jordan Taylor",
                    startTime: "2:00 PM",
                    endTime: "3:30 PM",
                    location: "Center",
                    status: "Scheduled",
                    clockInAt: nil,
                    clockOutAt: nil,
                    date: date
                ))
            }
        }
        
        return sessions
    }
    
    let assessmentTemplates: [RSAssessmentTemplate] = [
        RSAssessmentTemplate(
            id: "2",
            title: "Behavioral Assessment",
            subtitle: "Document behavioral observations and interventions",
            questionCount: 5,
            type: .behavioral
        ),
        RSAssessmentTemplate(
            id: "3",
            title: "ABC Incident Log",
            subtitle: "Document Antecedent, Behavior, and Consequence",
            questionCount: 7,
            type: .abcIncident
        ),
        RSAssessmentTemplate(
            id: "4",
            title: "Skill Acquisition Trial Sheet",
            subtitle: "Track skill acquisition trials and prompt levels",
            questionCount: 3,
            type: .skillAcquisition
        ),
        RSAssessmentTemplate(
            id: "5",
            title: "Preference Assessment",
            subtitle: "Assess client preferences and reinforcement",
            questionCount: 2,
            type: .preferenceAssessment
        ),
        RSAssessmentTemplate(
            id: "1",
            title: "Session Note",
            subtitle: "Complete session notes with location, participants, duration, goals, and summary",
            questionCount: 9,
            type: .sessionNote
        ),
        RSAssessmentTemplate(
            id: "7",
            title: "Safety / Incident Report",
            subtitle: "Document safety incidents and injuries",
            questionCount: 5,
            type: .safetyIncident
        )
    ]
}
