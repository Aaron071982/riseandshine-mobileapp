//
//  MockClinicalDocumentationService.swift
//  RiseAndShine
//
//  Mock clinical documentation service
//

import Foundation

class MockClinicalDocumentationService: ClinicalDocumentationServicing {
    func submitClinical(submission: RSClinicalSubmission) async throws {
        try await Task.sleep(nanoseconds: 800_000_000) // 0.8 seconds
        
        // Mock success - in real implementation, this would submit to backend
        print("✅ Clinical submission received for session \(submission.sessionId)")
        print("   - Treatment plan trials: \(submission.treatmentPlanTrials.count)")
        print("   - Session notes summary: \(submission.sessionNotes.summary.prefix(50))...")
    }
}
