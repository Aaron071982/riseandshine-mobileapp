//
//  AvailabilityRequest.swift
//  RiseAndShine
//
//  Availability request model
//

import Foundation

struct AvailabilityRequest: Identifiable, Codable {
    let id: String
    let userId: String
    let weekStartDate: Date // Monday of the week
    let blocks: [AvailabilityBlock]
    let preferredAreas: String?
    let preferredZipCodes: [String]?
    let createdAt: Date
    let status: RequestStatus
    
    init(id: String = UUID().uuidString, userId: String, weekStartDate: Date, blocks: [AvailabilityBlock], preferredAreas: String? = nil, preferredZipCodes: [String]? = nil, createdAt: Date = Date(), status: RequestStatus = .pending) {
        self.id = id
        self.userId = userId
        self.weekStartDate = weekStartDate
        self.blocks = blocks
        self.preferredAreas = preferredAreas
        self.preferredZipCodes = preferredZipCodes
        self.createdAt = createdAt
        self.status = status
    }
}

enum RequestStatus: String, Codable {
    case pending
    case approved
    case rejected
}


