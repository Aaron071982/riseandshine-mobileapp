//
//  TreatmentPlanServicing.swift
//  RiseAndShine
//
//  Treatment plan service protocol
//

import Foundation

protocol TreatmentPlanServicing {
    func fetchTreatmentPlans(sessionId: String) async throws -> [RSTreatmentPlan]
}
