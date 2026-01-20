//
//  AppError.swift
//  RiseAndShine
//
//  Unified error handling
//

import Foundation

enum AppError: LocalizedError {
    case networkError(String)
    case authenticationError(String)
    case validationError(String)
    case keychainError(String)
    case biometricError(String)
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .networkError(let message):
            return message
        case .authenticationError(let message):
            return message
        case .validationError(let message):
            return message
        case .keychainError(let message):
            return message
        case .biometricError(let message):
            return message
        case .unknown(let message):
            return message
        }
    }
    
    var friendlyMessage: String {
        return errorDescription ?? "An unexpected error occurred"
    }
}

