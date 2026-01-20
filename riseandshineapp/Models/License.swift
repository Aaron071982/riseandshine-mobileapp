//
//  License.swift
//  RiseAndShine
//
//  License model
//

import Foundation

struct License: Codable, Identifiable {
    let id: String
    let name: String
    let licenseNumber: String
    let expiresOn: Date
    
    var isExpired: Bool {
        expiresOn < Date()
    }
    
    var isExpiringSoon: Bool {
        let daysUntilExpiry = Calendar.current.dateComponents([.day], from: Date(), to: expiresOn).day ?? 0
        return daysUntilExpiry > 0 && daysUntilExpiry <= 30
    }
}

