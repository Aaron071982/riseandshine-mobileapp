//
//  MockAssessmentService.swift
//  RiseAndShine
//
//  Mock assessment service
//

import Foundation

class MockAssessmentService: AssessmentServicing {
    private var submissions: [AssessmentSubmission] = []
    
    func fetchTemplates(forSession sessionId: String?) async throws -> [RSAssessmentTemplate] {
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        // Return all available assessment templates
        return RSMockData.shared.assessmentTemplates
    }
    
    func submitAssessment(submission: AssessmentSubmission) async throws {
        try await Task.sleep(nanoseconds: 800_000_000) // 0.8 seconds
        
        // Store submission in memory
        submissions.append(submission)
    }
    
    func fetchRecentAssessments(limit: Int) async throws -> [AssessmentSubmission] {
        try await Task.sleep(nanoseconds: 400_000_000) // 0.4 seconds
        
        // Return most recent submissions, sorted by submittedAt descending
        return Array(submissions.sorted { $0.submittedAt > $1.submittedAt }.prefix(limit))
    }
}

