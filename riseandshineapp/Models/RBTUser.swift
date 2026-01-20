//
//  RBTUser.swift
//  RiseAndShine
//
//  RBT User model
//

import Foundation

struct RBTUser: Codable, Identifiable {
    let id: String
    let fullName: String
    let email: String
    let role: String
    let phone: String?
    let avatarURL: String?
    let licenses: [License]
    
    var firstName: String {
        fullName.components(separatedBy: " ").first ?? fullName
    }
}

