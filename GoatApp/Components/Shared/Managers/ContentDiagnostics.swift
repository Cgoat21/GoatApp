//
//  ContentDiagnostics.swift
//  GoatApp
//
//  Validates fact content for ID collisions, schema issues, and data quality
//

import Foundation

/// Diagnostics tool for validating fact content
enum ContentDiagnostics {
    /// Validates a collection of facts and returns warnings/errors
    /// - Parameter facts: Array of facts to validate
    /// - Returns: Array of warning/error messages
    static func validate(facts: [FactItem]) -> [String] {
        var issues: [String] = []
        
        // Check for duplicate IDs
        let duplicateIDs = findDuplicateIDs(in: facts)
        if !duplicateIDs.isEmpty {
            issues.append("❌ Found \(duplicateIDs.count) duplicate ID(s): \(duplicateIDs.joined(separator: ", "))")
        }
        
        // Check for unknown topic IDs
        let unknownTopics = findUnknownTopicIDs(in: facts)
        if !unknownTopics.isEmpty {
            issues.append("⚠️ Found facts with unknown topic IDs: \(unknownTopics.joined(separator: ", "))")
        }
        
        // Check for empty text
        let emptyTextFacts = findEmptyText(in: facts)
        if !emptyTextFacts.isEmpty {
            issues.append("❌ Found \(emptyTextFacts.count) fact(s) with empty text (IDs: \(emptyTextFacts.joined(separator: ", ")))")
        }
        
        // Check for extremely long text
        let longTextFacts = findLongText(in: facts)
        if !longTextFacts.isEmpty {
            issues.append("⚠️ Found \(longTextFacts.count) fact(s) with text > 500 characters (IDs: \(longTextFacts.joined(separator: ", ")))")
        }
        
        return issues
    }
    
    // MARK: - Validation Helpers
    
    /// Finds duplicate IDs in the facts array
    /// - Parameter facts: Array of facts to check
    /// - Returns: Array of duplicate ID strings
    private static func findDuplicateIDs(in facts: [FactItem]) -> [String] {
        var seenIDs: Set<String> = []
        var duplicates: Set<String> = []
        
        for fact in facts {
            if seenIDs.contains(fact.id) {
                duplicates.insert(fact.id)
            } else {
                seenIDs.insert(fact.id)
            }
        }
        
        return Array(duplicates).sorted()
    }
    
    /// Finds facts with topic IDs that don't exist in TopicsCatalog
    /// - Parameter facts: Array of facts to check
    /// - Returns: Array of unknown topic ID strings
    private static func findUnknownTopicIDs(in facts: [FactItem]) -> [String] {
        var unknownTopics: Set<String> = []
        let validTopicIDs = Set(DynamicCategoryManager.shared.categories.map { $0.topicID })
        
        for fact in facts {
            if !validTopicIDs.contains(fact.topicID) {
                unknownTopics.insert(fact.topicID)
            }
        }
        
        return Array(unknownTopics).sorted()
    }
    
    /// Finds facts with empty or whitespace-only text
    /// - Parameter facts: Array of facts to check
    /// - Returns: Array of fact IDs with empty text
    private static func findEmptyText(in facts: [FactItem]) -> [String] {
        facts
            .filter { $0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .map { $0.id }
    }
    
    /// Finds facts with extremely long text (> 500 characters)
    /// - Parameter facts: Array of facts to check
    /// - Returns: Array of fact IDs with long text
    private static func findLongText(in facts: [FactItem]) -> [String] {
        facts
            .filter { $0.text.count > 500 }
            .map { $0.id }
    }
    
    /// Prints a summary of fact statistics
    /// - Parameter facts: Array of facts to analyze
    static func printSummary(facts: [FactItem]) {
        print("\n📊 Content Diagnostics Summary:")
        print("   Total facts: \(facts.count)")
        
        // Count by topic
        var topicCounts: [String: Int] = [:]
        for fact in facts {
            topicCounts[fact.topicID, default: 0] += 1
        }
        
        print("   Facts by topic:")
        for (topicID, count) in topicCounts.sorted(by: { $0.key < $1.key }) {
            let topicName = DynamicCategoryManager.shared.categories.first(where: { $0.topicID == topicID })?.name ?? topicID
            print("      \(topicName): \(count)")
        }
        
        // Count facts with subtopics
        let factsWithSubtopic = facts.filter { $0.subtopicID != nil }.count
        print("   Facts with subtopics: \(factsWithSubtopic)")
        
        // Average text length
        let avgLength = facts.isEmpty ? 0 : facts.map { $0.text.count }.reduce(0, +) / facts.count
        print("   Average text length: \(avgLength) characters")
    }
}

