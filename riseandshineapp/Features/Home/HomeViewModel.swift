//
//  HomeViewModel.swift
//  RiseAndShine
//
//  Home view model
//

import Foundation
import SwiftUI
import Combine

enum HomeLoadState: Equatable {
    case idle
    case loading
    case loaded
    case empty
    case error(String)
    
    static func == (lhs: HomeLoadState, rhs: HomeLoadState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.loading, .loading), (.loaded, .loaded), (.empty, .empty):
            return true
        case (.error(let lhsMsg), .error(let rhsMsg)):
            return lhsMsg == rhsMsg
        default:
            return false
        }
    }
}

@MainActor
class HomeViewModel: ObservableObject {
    @Published var todaySessions: [Session] = []
    @Published var clients: [String: Client] = [:]
    @Published var loadState: HomeLoadState = .idle
    @Published var errorMessage: String?
    
    var scheduleService: ScheduleServicing
    var notificationManager: NotificationManager
    var notificationsEnabled: Bool
    private var hasLoaded = false
    
    init(scheduleService: ScheduleServicing, notificationManager: NotificationManager? = nil, notificationsEnabled: Bool = false) {
        self.scheduleService = scheduleService
        self.notificationManager = notificationManager ?? NotificationManager.shared
        self.notificationsEnabled = notificationsEnabled
    }
    
    func loadTodaySessions() async {
        // Prevent multiple simultaneous loads
        guard loadState != .loading else { return }
        
        loadState = .loading
        errorMessage = nil
        
        do {
            let sessions = try await scheduleService.fetchSessions(forDate: Date())
            todaySessions = sessions.sorted { session1, session2 in
                guard let time1 = parseTime(session1.startTime),
                      let time2 = parseTime(session2.startTime) else {
                    return false
                }
                return time1 < time2
            }
            
            // Schedule notifications if enabled
            if notificationsEnabled {
                await notificationManager.scheduleSessionNotifications(for: todaySessions)
            }
            
            // Update load state
            if todaySessions.isEmpty {
                loadState = .empty
            } else {
                loadState = .loaded
            }
            
            hasLoaded = true
        } catch {
            let errorMsg = (error as? AppError)?.friendlyMessage ?? "Failed to load sessions"
            errorMessage = errorMsg
            loadState = .error(errorMsg)
        }
    }
    
    var isLoading: Bool {
        loadState == .loading
    }
    
    func clockIn(sessionId: String) async -> Bool {
        do {
            let updatedSession = try await scheduleService.clockIn(sessionId: sessionId)
            if let index = todaySessions.firstIndex(where: { $0.id == sessionId }) {
                todaySessions[index] = updatedSession
            }
            return true
        } catch {
            errorMessage = (error as? AppError)?.friendlyMessage ?? "Failed to clock in"
            return false
        }
    }
    
    func clockOut(sessionId: String, signature: SignaturePayload?, guardianUnavailable: GuardianUnavailablePayload?) async -> Bool {
        do {
            let updatedSession = try await scheduleService.clockOut(sessionId: sessionId, signature: signature, guardianUnavailable: guardianUnavailable)
            if let index = todaySessions.firstIndex(where: { $0.id == sessionId }) {
                todaySessions[index] = updatedSession
                
                // Cancel clock out notification, schedule signature reminder if needed
                notificationManager.cancelNotifications(for: sessionId)
                
                if updatedSession.signatureStatus != .signed {
                    await notificationManager.scheduleSignatureReminder(for: updatedSession)
                }
            }
            return true
        } catch {
            errorMessage = (error as? AppError)?.friendlyMessage ?? "Failed to clock out"
            return false
        }
    }
    
    private func parseTime(_ timeString: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.date(from: timeString)
    }
}

