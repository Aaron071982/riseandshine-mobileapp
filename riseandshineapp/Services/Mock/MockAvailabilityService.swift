//
//  MockAvailabilityService.swift
//  RiseAndShine
//
//  Mock availability service
//

import Foundation

class MockAvailabilityService: AvailabilityServicing {
    private var requests: [AvailabilityRequest] = []
    
    init() {
        // Initialize with empty requests for now
    }
    
    func fetchAvailabilityRequests() async throws -> [AvailabilityRequest] {
        try await Task.sleep(nanoseconds: 400_000_000) // 0.4 seconds
        
        return requests
    }
    
    func submitAvailabilityRequest(_ request: AvailabilityRequest) async throws -> AvailabilityRequest {
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        // In real implementation, would get ID from backend
        let updatedRequests = requests + [request]
        requests = updatedRequests
        
        return request
    }
}

