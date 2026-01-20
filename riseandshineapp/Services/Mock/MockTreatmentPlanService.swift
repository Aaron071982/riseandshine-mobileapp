//
//  MockTreatmentPlanService.swift
//  RiseAndShine
//
//  Mock treatment plan service
//

import Foundation

class MockTreatmentPlanService: TreatmentPlanServicing {
    func fetchTreatmentPlans(sessionId: String) async throws -> [RSTreatmentPlan] {
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        // Return 2-3 treatment plans per session
        return [
            RSTreatmentPlan(
                id: "plan-1",
                title: "Brush Teeth",
                description: "Practice independent tooth brushing with minimal prompts",
                targets: [
                    RSTarget(
                        id: "target-1",
                        name: "Initiates brushing with verbal prompt",
                        instruction: "Say 'time to brush teeth' and observe if client picks up toothbrush",
                        trialCount: 8
                    ),
                    RSTarget(
                        id: "target-2",
                        name: "Completes full brushing sequence",
                        instruction: "Client brushes all teeth surfaces for 2 minutes",
                        trialCount: 5
                    )
                ]
            ),
            RSTreatmentPlan(
                id: "plan-2",
                title: "Sharing with Sibling",
                description: "Practice sharing toys and taking turns during play",
                targets: [
                    RSTarget(
                        id: "target-3",
                        name: "Shares preferred toy when asked",
                        instruction: "Present preferred toy, ask 'can you share with [sibling name]?'",
                        trialCount: 10
                    )
                ]
            ),
            RSTreatmentPlan(
                id: "plan-3",
                title: "Following Directions",
                description: "Follow 2-step directions in natural environment",
                targets: [
                    RSTarget(
                        id: "target-4",
                        name: "Follows 2-step direction",
                        instruction: "Give direction like 'pick up the book and put it on the table'",
                        trialCount: 6
                    )
                ]
            )
        ]
    }
}
