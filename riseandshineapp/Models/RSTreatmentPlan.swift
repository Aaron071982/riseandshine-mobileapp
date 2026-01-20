//
//  RSTreatmentPlan.swift
//  RiseAndShine
//
//  Treatment plan models for BCBA-assigned plans
//

import Foundation

struct RSTreatmentPlan: Identifiable, Codable, Hashable {
    let id: String
    let title: String              // e.g. "Brush Teeth"
    let description: String?       // short BCBA note
    let targets: [RSTarget]
}

struct RSTarget: Identifiable, Codable, Hashable {
    let id: String
    let name: String               // e.g. "Initiates brushing with prompt"
    let instruction: String?       // optional instructions
    let trialCount: Int            // e.g. 10
}

enum RSTrialResult: String, Codable, Hashable {
    case plus = "+"
    case minus = "-"
    case prompt = "P"
    case na = "N/A"
}

struct RSTargetTrials: Identifiable, Codable {
    let id: String
    let targetId: String
    var results: [RSTrialResult]   // length = trialCount
}
