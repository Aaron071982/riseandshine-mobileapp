//
//  Client.swift
//  RiseAndShine
//
//  Client model
//

import Foundation

struct Client: Codable, Identifiable {
    let id: String
    let fullName: String
    let initials: String
    let notes: String?
}

