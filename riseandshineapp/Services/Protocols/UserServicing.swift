//
//  UserServicing.swift
//  RiseAndShine
//
//  User service protocol
//

import Foundation

protocol UserServicing {
    func fetchCurrentUser() async throws -> RBTUser
}

