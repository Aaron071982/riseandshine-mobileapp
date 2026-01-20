//
//  CalendarViewModel.swift
//  RiseAndShine
//
//  Calendar view model
//

import Foundation
import SwiftUI
import Combine

@MainActor
class CalendarViewModel: ObservableObject {
    @Published var sessions: [Session] = []
    @Published var currentMonth: Date = Date()
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var selectedDate: Date?
    @Published var selectedDateSessions: [Session] = []
    
    var scheduleService: ScheduleServicing
    
    init(scheduleService: ScheduleServicing) {
        self.scheduleService = scheduleService
    }
    
    func loadSessions() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedSessions = try await scheduleService.fetchSessions(forMonth: currentMonth)
            sessions = fetchedSessions
        } catch {
            errorMessage = (error as? AppError)?.friendlyMessage ?? "Failed to load sessions"
        }
        
        isLoading = false
    }
    
    func loadSessions(for date: Date) async {
        do {
            let fetchedSessions = try await scheduleService.fetchSessions(forDate: date)
            selectedDateSessions = fetchedSessions
        } catch {
            errorMessage = (error as? AppError)?.friendlyMessage ?? "Failed to load sessions"
        }
    }
    
    func sessions(for date: Date) -> [Session] {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dateString = dateFormatter.string(from: date)
        
        return sessions.filter { $0.date == dateString }
    }
    
    func hasSessions(for date: Date) -> Bool {
        !sessions(for: date).isEmpty
    }
    
    func hasCompletedSessions(for date: Date) -> Bool {
        sessions(for: date).contains { $0.attendance == .present || $0.isCompleted }
    }
}

