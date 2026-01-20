//
//  AssessmentsViewModel.swift
//  RiseAndShine
//
//  Assessments view model
//

import Foundation
import SwiftUI
import Combine

@MainActor
class AssessmentsViewModel: ObservableObject {
    @Published var todaySessions: [Session] = []
    @Published var clients: [String: Client] = [:]
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    var scheduleService: ScheduleServicing
    
    init(scheduleService: ScheduleServicing) {
        self.scheduleService = scheduleService
    }
    
    func loadTodaySessions() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let sessions = try await scheduleService.fetchSessions(forDate: Date())
            todaySessions = sessions
        } catch {
            errorMessage = (error as? AppError)?.friendlyMessage ?? "Failed to load sessions"
        }
        
        isLoading = false
    }
}

