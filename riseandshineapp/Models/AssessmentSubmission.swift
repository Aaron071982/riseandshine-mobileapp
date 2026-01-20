//
//  AssessmentSubmission.swift
//  RiseAndShine
//
//  Assessment Submission model
//

import Foundation

struct AssessmentSubmission: Codable, Identifiable {
    let id: String
    let sessionId: String?
    let templateId: String
    let answers: [String: AnyCodable]
    let submittedAt: Date
    
    init(id: String = UUID().uuidString, sessionId: String?, templateId: String, answers: [String: AnyCodable], submittedAt: Date = Date()) {
        self.id = id
        self.sessionId = sessionId
        self.templateId = templateId
        self.answers = answers
        self.submittedAt = submittedAt
    }
}

// Helper to encode/decode dictionaries with Any values
struct AnyCodable: Codable, Hashable {
    let value: String // Store as JSON string for flexibility
    
    init(_ value: Any) {
        // Convert value to JSON string for flexibility
        // Handle primitive types directly (JSONSerialization requires arrays/dictionaries at top level)
        if let string = value as? String {
            self.value = string
        } else if let int = value as? Int {
            self.value = String(int)
        } else if let double = value as? Double {
            self.value = String(double)
        } else if let bool = value as? Bool {
            self.value = String(bool)
        } else if value is NSNull {
            self.value = "null"
        } else if let anyCodable = value as? AnyCodable {
            // If it's already an AnyCodable, use its value directly
            self.value = anyCodable.value
        } else if let array = value as? [Any] {
            // Array: recursively convert to JSON-compatible types
            let jsonArray = array.map { AnyCodable.convertToJSONValue($0) }
            if let data = try? JSONSerialization.data(withJSONObject: jsonArray),
               let string = String(data: data, encoding: .utf8) {
                self.value = string
            } else {
                self.value = "\(array)"
            }
        } else if let dict = value as? [String: Any] {
            // Dictionary: recursively convert to JSON-compatible types
            let jsonDict = dict.mapValues { AnyCodable.convertToJSONValue($0) }
            if let data = try? JSONSerialization.data(withJSONObject: jsonDict),
               let string = String(data: data, encoding: .utf8) {
                self.value = string
            } else {
                self.value = "\(dict)"
            }
        } else {
            // Fallback: string representation for other types
            self.value = "\(value)"
        }
    }
    
    // Recursively convert Any value to JSON-compatible type (Any, but only JSON types)
    private static func convertToJSONValue(_ value: Any) -> Any {
        if let anyCodable = value as? AnyCodable {
            // Extract the underlying value from AnyCodable
            // Try to decode as JSON first (for complex types stored as JSON strings)
            if let data = anyCodable.value.data(using: .utf8),
               let decoded = try? JSONSerialization.jsonObject(with: data) {
                return convertToJSONValue(decoded)
            }
            // For primitive types stored as strings, try to parse them back
            let stringValue = anyCodable.value
            if stringValue == "true" {
                return true
            } else if stringValue == "false" {
                return false
            } else if stringValue == "null" {
                return NSNull()
            } else if let intValue = Int(stringValue) {
                return intValue
            } else if let doubleValue = Double(stringValue) {
                return doubleValue
            } else {
                // Plain string value
                return stringValue
            }
        } else if let string = value as? String {
            return string
        } else if let int = value as? Int {
            return int
        } else if let double = value as? Double {
            return double
        } else if let bool = value as? Bool {
            return bool
        } else if value is NSNull {
            return NSNull()
        } else if let array = value as? [Any] {
            // Recursively convert array elements
            return array.map { convertToJSONValue($0) }
        } else if let dict = value as? [String: Any] {
            // Recursively convert dictionary values
            return dict.mapValues { convertToJSONValue($0) }
        } else {
            // Fallback: convert to string
            return "\(value)"
        }
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        value = try container.decode(String.self)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(value)
    }
    
    // Helper to decode value back
    func decodedValue() -> Any? {
        guard let data = value.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) else {
            return value
        }
        return json
    }
}

