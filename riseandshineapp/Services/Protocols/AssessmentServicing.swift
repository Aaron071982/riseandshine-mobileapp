//
//  AssessmentServicing.swift
//  RiseAndShine
//
//  Assessment service protocol
//

import Foundation

protocol AssessmentServicing {
    func fetchTemplates(forSession sessionId: String?) async throws -> [RSAssessmentTemplate]
    func submitAssessment(submission: AssessmentSubmission) async throws
    func fetchRecentAssessments(limit: Int) async throws -> [AssessmentSubmission]
}

