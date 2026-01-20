//
//  CalendarDayDetailSheet.swift
//  RiseAndShine
//
//  Calendar day detail sheet wrapper
//

import SwiftUI

struct CalendarDayDetailSheet: View {
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    
    let date: Date
    let onDismiss: () -> Void
    
    @State private var sessions: [Session] = []
    @State private var isLoading = false
    
    var body: some View {
        DayDetailSheet(date: date, sessions: $sessions)
            .environmentObject(appContainer)
            .environmentObject(appState)
            .onAppear {
                loadSessions()
            }
    }
    
    @MainActor
    private func loadSessions() {
        isLoading = true
        Task {
            do {
                let fetchedSessions = try await appContainer.scheduleService.fetchSessions(forDate: date)
                sessions = fetchedSessions
            } catch {
                // Handle error
            }
            isLoading = false
        }
    }
}


