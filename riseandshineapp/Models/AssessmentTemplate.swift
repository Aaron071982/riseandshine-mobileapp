//
//  AssessmentTemplate.swift
//  RiseAndShine
//
//  Assessment Template model
//

import Foundation

struct AssessmentTemplate: Codable, Identifiable {
    let id: String
    let title: String
    let description: String
    let questions: [AssessmentQuestion]
}

