//
//  WidgetFactProviding.swift
//  GoatAppWidget
//
//  Shared protocol for widget fact providers
//

import Foundation

/// Protocol for widgets that provide facts
protocol WidgetFactProviding {
    /// Loads a fact based on the provider's filtering rules
    /// - Parameter topicID: Optional topic ID to filter by (nil = all topics)
    /// - Returns: A FactItem, or nil if no facts are available
    func loadFact(topicID: String?) -> FactItem?
}

/// Base implementation of WidgetFactProviding
struct BaseWidgetFactProvider: WidgetFactProviding {
    /// Loads a fact, optionally filtered by topic
    /// - Parameter topicID: Optional topic ID to filter by (nil = all topics)
    /// - Returns: A FactItem, or nil if no facts are available
    func loadFact(topicID: String?) -> FactItem? {
        let filteredFacts = WidgetFactLoader.loadFilteredFacts()
        
        // Apply topic filter if specified
        let availableFacts: [FactItem]
        if let topicID = topicID {
            availableFacts = filteredFacts.filter { $0.topicID == topicID }
        } else {
            availableFacts = filteredFacts
        }
        
        guard !availableFacts.isEmpty else {
            return nil
        }
        
        // Get last shown fact ID to avoid immediate repeats
        let lastFactID = SharedStorage.loadLastWidgetFactID()
        
        // Filter out the last fact if there are other options
        let candidates: [FactItem]
        if let lastID = lastFactID, availableFacts.count > 1 {
            candidates = availableFacts.filter { $0.id != lastID }
        } else {
            candidates = availableFacts
        }
        
        // Select random fact
        guard let randomFact = candidates.randomElement() ?? availableFacts.randomElement() else {
            return nil
        }
        
        // Save the selected fact ID
        SharedStorage.saveLastWidgetFactID(randomFact.id)
        
        return randomFact
    }
}

/// Provider for quote-only facts (motivation/philosophy topics)
struct QuoteOnlyProviderType: WidgetFactProviding {
    func loadFact(topicID: String?) -> FactItem? {
        let filteredFacts = WidgetFactLoader.loadFilteredFacts()
        
        // Only include motivation and philosophy topics
        let quoteTopics = ["motivation", "philosophy", "religion-belief"]
        let quoteFacts = filteredFacts.filter { quoteTopics.contains($0.topicID) }
        
        guard !quoteFacts.isEmpty else {
            return nil
        }
        
        // Get last shown fact ID to avoid immediate repeats
        let lastFactID = SharedStorage.loadLastWidgetFactID()
        
        // Filter out the last fact if there are other options
        let candidates: [FactItem]
        if let lastID = lastFactID, quoteFacts.count > 1 {
            candidates = quoteFacts.filter { $0.id != lastID }
        } else {
            candidates = quoteFacts
        }
        
        // Select random fact
        guard let randomFact = candidates.randomElement() ?? quoteFacts.randomElement() else {
            return nil
        }
        
        // Save the selected fact ID
        SharedStorage.saveLastWidgetFactID(randomFact.id)
        
        return randomFact
    }
}

/// Provider for daily facts (deterministic based on date)
struct DailyFactProviderType: WidgetFactProviding {
    func loadFact(topicID: String?) -> FactItem? {
        let filteredFacts = WidgetFactLoader.loadFilteredFacts()
        
        // Apply topic filter if specified
        let availableFacts: [FactItem]
        if let topicID = topicID {
            availableFacts = filteredFacts.filter { $0.topicID == topicID }
        } else {
            availableFacts = filteredFacts
        }
        
        guard !availableFacts.isEmpty else {
            return nil
        }
        
        // Use date-based seed for deterministic selection (same fact per day)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let daysSinceEpoch = calendar.dateComponents([.day], from: Date(timeIntervalSince1970: 0), to: today).day ?? 0
        
        // Use day as seed for pseudo-random selection
        let index = daysSinceEpoch % availableFacts.count
        return availableFacts[index]
    }
}

