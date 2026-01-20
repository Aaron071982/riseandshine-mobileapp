//
//  AvailabilityBlock.swift
//  RiseAndShine
//
//  Availability block model for weekly timesheet
//

import Foundation

struct AvailabilityBlock: Identifiable, Codable {
    let id: String
    let weekday: Int // 1-7 (Sunday-Saturday)
    let startTime: String // HH:mm format
    let endTime: String
    var isSelected: Bool
    
    init(id: String = UUID().uuidString, weekday: Int, startTime: String, endTime: String, isSelected: Bool = false) {
        self.id = id
        self.weekday = weekday
        self.startTime = startTime
        self.endTime = endTime
        self.isSelected = isSelected
    }
}


