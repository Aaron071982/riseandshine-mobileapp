//
//  SignatureStorage.swift
//  RiseAndShine
//
//  Utility for saving and loading signature images
//

import Foundation
import UIKit

class SignatureStorage {
    static let shared = SignatureStorage()
    
    private let fileManager = FileManager.default
    private let signaturesDirectory: URL
    
    init() {
        let documentsPath = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        signaturesDirectory = documentsPath.appendingPathComponent("Signatures", isDirectory: true)
        
        // Create signatures directory if it doesn't exist
        if !fileManager.fileExists(atPath: signaturesDirectory.path) {
            try? fileManager.createDirectory(at: signaturesDirectory, withIntermediateDirectories: true)
        }
    }
    
    /// Save signature image data and return file path
    func saveSignature(_ imageData: Data, forSessionId sessionId: String) throws -> String {
        let timestamp = Int(Date().timeIntervalSince1970)
        let filename = "\(sessionId)_\(timestamp).png"
        let fileURL = signaturesDirectory.appendingPathComponent(filename)
        
        try imageData.write(to: fileURL)
        
        // Return relative path for storage in model
        return filename
    }
    
    /// Load signature image from file path
    func loadSignature(fromPath path: String) -> UIImage? {
        let fileURL = signaturesDirectory.appendingPathComponent(path)
        guard fileManager.fileExists(atPath: fileURL.path),
              let imageData = try? Data(contentsOf: fileURL),
              let image = UIImage(data: imageData) else {
            return nil
        }
        return image
    }
    
    /// Delete signature file
    func deleteSignature(atPath path: String) {
        let fileURL = signaturesDirectory.appendingPathComponent(path)
        try? fileManager.removeItem(at: fileURL)
    }
    
    /// Get full file URL for a signature path
    func fullURL(forPath path: String) -> URL {
        return signaturesDirectory.appendingPathComponent(path)
    }
}


