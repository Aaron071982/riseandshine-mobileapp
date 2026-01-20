//
//  AuthServicing.swift
//  RiseAndShine
//
//  Authentication service protocol
//

import Foundation

struct AuthSession: Codable {
    let token: String
    let user: RBTUser
}

protocol AuthServicing {
    func sendOTP(email: String) async throws
    func verifyOTP(email: String, code: String) async throws -> AuthSession
    func logout() async throws
}

