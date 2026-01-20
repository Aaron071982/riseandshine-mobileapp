//
//  SignaturePayload.swift
//  RiseAndShine
//
//  Signature payload model for clock out
//

import Foundation

struct SignaturePayload: Codable {
    let sessionId: String
    let imageData: Data // PNG data
    let signerName: String?
    let signedAt: Date
}

struct GuardianUnavailablePayload: Codable {
    let sessionId: String
    let reason: String
    let note: String
    let recordedAt: Date
}

enum SignatureStatus: String, Codable {
    case none
    case required
    case signed
    case missing
}

