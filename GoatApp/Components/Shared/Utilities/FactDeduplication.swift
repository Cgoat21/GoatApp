//
//  FactDeduplication.swift
//  GoatApp
//
//  De-duplication system for facts using text hashing
//

import Foundation
import CryptoKit

/// Handles fact de-duplication using text hashing
public struct FactDeduplication {
    
    /// Normalizes fact text for hashing (removes extra whitespace, lowercases, etc.)
    public static func normalizeText(_ text: String) -> String {
        return text
            .lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .replacingOccurrences(of: #"[^\w\s]"#, with: "", options: .regularExpression)
    }
    
    /// Generates a SHA256 hash of the normalized fact text
    public static func generateTextHash(_ text: String) -> String {
        let normalized = normalizeText(text)
        let data = Data(normalized.utf8)
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }
    
    /// Checks if two facts are duplicates based on text hash
    public static func areDuplicates(_ text1: String, _ text2: String) -> Bool {
        return generateTextHash(text1) == generateTextHash(text2)
    }
}

