//
//  MockUserService.swift
//  RiseAndShine
//
//  Mock user service
//

import Foundation

class MockUserService: UserServicing {
    func fetchCurrentUser() async throws -> RBTUser {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 800_000_000) // 0.8 seconds
        
        // Return mock user data
        return RBTUser(
            id: "user-1",
            fullName: "Sarah Johnson",
            email: "sarah.johnson@example.com",
            role: "RBT",
            phone: "+1 (555) 123-4567",
            avatarURL: nil,
            licenses: [
                License(
                    id: "license-1",
                    name: "RBT Certification",
                    licenseNumber: "RBT-12345",
                    expiresOn: Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()
                ),
                License(
                    id: "license-2",
                    name: "CPR Certification",
                    licenseNumber: "CPR-67890",
                    expiresOn: Calendar.current.date(byAdding: .month, value: 6, to: Date()) ?? Date()
                )
            ]
        )
    }
}

