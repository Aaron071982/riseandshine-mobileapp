//
//  MockAuthService.swift
//  RiseAndShine
//
//  Mock authentication service
//

import Foundation

class MockAuthService: AuthServicing {
    // Auto-approve email and code for development
    private let autoApproveEmail = "aaronsiam21@gmail.com"
    private let autoApproveCode = "111111" // 6 digits to match OTP input requirement
    
    func sendOTP(email: String) async throws {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        // Validate email format
        guard Validators.isValidEmail(email) else {
            throw AppError.validationError("Please enter a valid email address")
        }
        
        // In a real app, this would send an OTP to the email
        // For mock, we just succeed
    }
    
    func verifyOTP(email: String, code: String) async throws -> AuthSession {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        // Auto-approve for development email with correct code
        if email.lowercased() == autoApproveEmail.lowercased() {
            guard code == autoApproveCode else {
                throw AppError.authenticationError("Invalid verification code. Please try again.")
            }
        } else {
            // For other emails, accept any code for now (can be changed later)
            // throw AppError.authenticationError("Invalid verification code. Please try again.")
        }
        
        // Generate mock token and user
        let token = UUID().uuidString
        let user = RBTUser(
            id: "user-1",
            fullName: "Sarah Johnson",
            email: email,
            role: "RBT",
            phone: "+1 (555) 123-4567",
            avatarURL: nil,
            licenses: [
                License(
                    id: "license-1",
                    name: "RBT Certification",
                    licenseNumber: "RBT-12345",
                    expiresOn: Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()
                )
            ]
        )
        
        return AuthSession(token: token, user: user)
    }
    
    func logout() async throws {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        // In a real app, this would invalidate the token on the server
    }
}

