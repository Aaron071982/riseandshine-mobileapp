//
//  AssessmentQuestion.swift
//  RiseAndShine
//
//  Assessment Question model
//

import Foundation

struct AssessmentQuestion: Codable, Identifiable {
    let id: String
    let prompt: String
    let type: QuestionType
}

enum QuestionType: String, Codable {
    case rating // 1-5 scale
    case yesNo
    case shortText
}

