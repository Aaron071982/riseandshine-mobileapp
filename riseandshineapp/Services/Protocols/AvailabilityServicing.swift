//
//  AvailabilityServicing.swift
//  RiseAndShine
//
//  Availability service protocol
//

import Foundation

protocol AvailabilityServicing {
    func fetchAvailabilityRequests() async throws -> [AvailabilityRequest]
    func submitAvailabilityRequest(_ request: AvailabilityRequest) async throws -> AvailabilityRequest
}


