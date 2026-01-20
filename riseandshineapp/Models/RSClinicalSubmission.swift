//
//  RSClinicalSubmission.swift
//  RiseAndShine
//
//  Clinical documentation submission model
//

import Foundation

struct RSClinicalSubmission: Codable {
    let sessionId: String
    let treatmentPlanTrials: [RSTargetTrials]
    let sessionNotes: RSSessionNotesSubmission
    let submittedAt: Date
}

struct RSSessionNotesSubmission: Codable {
    let whereServicesWere: String
    let whosInvolved: String
    let duration: String
    let endTime: String
    let goalsWorkedOn: String
    let behaviorsObserved: String
    let reinforcersUsed: String
    let generalComments: String
    let summary: String
}
