//
//  ScheduleServicing.swift
//  RiseAndShine
//
//  Schedule service protocol
//

import Foundation

protocol ScheduleServicing {
    func fetchSessions(forMonth month: Date) async throws -> [Session]
    func fetchSessions(forDate date: Date) async throws -> [Session]
    func clockIn(sessionId: String) async throws -> Session
    func clockOut(sessionId: String, signature: SignaturePayload?, guardianUnavailable: GuardianUnavailablePayload?) async throws -> Session
    func markAttendance(sessionId: String, attendance: AttendanceStatus) async throws -> Session
}

