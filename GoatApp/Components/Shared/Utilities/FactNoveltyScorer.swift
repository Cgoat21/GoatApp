//
//  FactNoveltyScorer.swift
//  GoatApp
//
//  Novelty scoring system to filter out boring/overused facts
//

import Foundation

/// Scores fact novelty (how surprising/unknown it is)
/// Higher scores = more novel/interesting
public struct FactNoveltyScorer {
    
    /// Scores a fact's novelty from 1-100
    /// Returns nil if fact should be rejected (too boring)
    public static func scoreNovelty(_ text: String) -> Int? {
        var score = 50 // Base score
        
        // Positive indicators (increase score)
        if containsSpecificDate(text) { score += 15 }
        if containsSpecificPlace(text) { score += 10 }
        if containsMechanismOrSystem(text) { score += 15 }
        if containsNamedPolicy(text) { score += 10 }
        if isBureaucratic(text) { score += 10 }
        if isEconomic(text) { score += 8 }
        if isLogistical(text) { score += 8 }
        if isTechnological(text) { score += 7 }
        
        // Negative indicators (decrease score)
        if isOverusedTrivia(text) { score -= 30 }
        if isTooFamous(text) { score -= 25 }
        if isObvious(text) { score -= 20 }
        if isTooGeneric(text) { score -= 15 }
        if lacksSpecificity(text) { score -= 10 }
        
        // Clamp score between 1-100
        score = max(1, min(100, score))
        
        // Only return if score is above threshold (70+)
        return score >= 70 ? score : nil
    }
    
    // MARK: - Positive Indicators
    
    private static func containsSpecificDate(_ text: String) -> Bool {
        let datePattern = #"\b\d{3,4}\s*(AD|BC|CE|BCE|century)\b"#
        return text.range(of: datePattern, options: .regularExpression) != nil
    }
    
    private static func containsSpecificPlace(_ text: String) -> Bool {
        let placeIndicators = ["town", "city", "country", "empire", "kingdom", "region", "province", "colony"]
        return placeIndicators.contains { text.lowercased().contains($0) }
    }
    
    private static func containsMechanismOrSystem(_ text: String) -> Bool {
        let systemWords = ["system", "method", "mechanism", "process", "procedure", "protocol", "standard"]
        return systemWords.contains { text.lowercased().contains($0) }
    }
    
    private static func containsNamedPolicy(_ text: String) -> Bool {
        let policyWords = ["policy", "law", "decree", "edict", "regulation", "rule", "standard"]
        return policyWords.contains { text.lowercased().contains($0) }
    }
    
    private static func isBureaucratic(_ text: String) -> Bool {
        let bureaucraticWords = ["tax", "official", "bureaucrat", "administrative", "government", "authority"]
        return bureaucraticWords.contains { text.lowercased().contains($0) }
    }
    
    private static func isEconomic(_ text: String) -> Bool {
        let economicWords = ["currency", "trade", "market", "economic", "financial", "monetary", "commerce"]
        return economicWords.contains { text.lowercased().contains($0) }
    }
    
    private static func isLogistical(_ text: String) -> Bool {
        let logisticalWords = ["transport", "delivery", "supply", "logistics", "route", "network", "infrastructure"]
        return logisticalWords.contains { text.lowercased().contains($0) }
    }
    
    private static func isTechnological(_ text: String) -> Bool {
        let techWords = ["invention", "technology", "device", "machine", "engineering", "innovation"]
        return techWords.contains { text.lowercased().contains($0) }
    }
    
    // MARK: - Negative Indicators
    
    private static func isOverusedTrivia(_ text: String) -> Bool {
        let overusedPatterns = [
            "first person to",
            "largest in the world",
            "most famous",
            "well-known",
            "common knowledge",
            "everyone knows"
        ]
        return overusedPatterns.contains { text.lowercased().contains($0) }
    }
    
    private static func isTooFamous(_ text: String) -> Bool {
        let famousPatterns = [
            "napoleon",
            "hitler",
            "einstein",
            "shakespeare",
            "da vinci",
            "world war",
            "great wall of china"
        ]
        return famousPatterns.contains { text.lowercased().contains($0) }
    }
    
    private static func isObvious(_ text: String) -> Bool {
        let obviousPatterns = [
            "is a",
            "was a",
            "are a",
            "were a",
            "consists of",
            "made up of"
        ]
        return obviousPatterns.contains { text.lowercased().contains($0) }
    }
    
    private static func isTooGeneric(_ text: String) -> Bool {
        let genericWords = ["many", "some", "several", "various", "different", "various"]
        let count = genericWords.filter { text.lowercased().contains($0) }.count
        return count >= 2
    }
    
    private static func lacksSpecificity(_ text: String) -> Bool {
        // Check if text is too short or lacks detail
        let words = text.components(separatedBy: .whitespaces)
        return words.count < 10
    }
}

