//
//  BiometricManager.swift
//  RiseAndShine
//
//  Face ID / Touch ID authentication
//

import Foundation
import LocalAuthentication

class BiometricManager {
    var isAvailable: Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }
    
    var biometricType: BiometricType {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return .none
        }
        
        switch context.biometryType {
        case .faceID:
            return .faceID
        case .touchID:
            return .touchID
        default:
            return .none
        }
    }
    
    func authenticate(reason: String = "Authenticate to access Rise & Shine") async throws -> Bool {
        // Create fresh context for each authentication attempt
        // LAContext can only be used once per authentication attempt on real devices
        let context = LAContext()
        var error: NSError?
        
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            throw BiometricError.notAvailable
        }
        
        do {
            return try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            )
        } catch {
            throw BiometricError(error)
        }
    }
}

enum BiometricType {
    case faceID
    case touchID
    case none
}

enum BiometricError: Error {
    case notAvailable
    case authenticationFailed
    case userCancel
    case systemCancel
    case unknown
    
    init(_ error: Error) {
        if let laError = error as? LAError {
            switch laError.code {
            case .biometryNotAvailable, .biometryNotEnrolled, .biometryLockout:
                self = .notAvailable
            case .authenticationFailed:
                self = .authenticationFailed
            case .userCancel:
                self = .userCancel
            case .systemCancel:
                self = .systemCancel
            default:
                self = .unknown
            }
        } else {
            self = .unknown
        }
    }
    
    var localizedDescription: String {
        switch self {
        case .notAvailable:
            return "Biometric authentication is not available on this device"
        case .authenticationFailed:
            return "Authentication failed. Please try again."
        case .userCancel:
            return "Authentication was canceled"
        case .systemCancel:
            return "Authentication was canceled by the system"
        case .unknown:
            return "An unknown error occurred"
        }
    }
}

