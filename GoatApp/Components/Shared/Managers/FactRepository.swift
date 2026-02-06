//
//  FactRepository.swift
//  GoatApp
//
//  Repository for filtering facts based on interest categories and topic filters
//

import Foundation

class FactRepository {
    static let shared = FactRepository()
    
    private init() {
        // No bundle loading - facts come from Supabase via FactManager
    }
    
    /// Category names that count as General (fallback when Supabase categories haven't loaded)
    private static let generalCategoryNames: Set<String> = [
        "general", "did you know", "didyouknow", "did-you-know",
        "trivia", "fun facts", "funfacts"
    ]
    
    /// Maps Fact.category string to topic ID from DynamicCategoryManager (Supabase)
    /// Uses a fallback for known General category names so General facts show even before categories load.
    func mapCategoryToTopicID(_ category: String) -> String? {
        let trimmed = category.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        // Try DynamicCategoryManager first (Supabase metadata)
        if let topicID = DynamicCategoryManager.shared.getTopicID(for: trimmed) {
            return topicID
        }
        // Fallback: treat known General-like names as "general" so those facts show by default
        let normalized = trimmed.lowercased()
        if Self.generalCategoryNames.contains(normalized) {
            return "general"
        }
        return nil
    }
    
    /// Topic IDs that count as "General". Default feed and fallback when no filter or empty result.
    private static let generalTopicIDs: Set<String> = ["general", "didyouknow", "did-you-know"]
    
    /// Gets the allowed topic IDs based on AppState filtering rules
    /// Non-premium: only General is allowed. Premium: uses selected topic or interests.
    private func getAllowedTopicIDs(from appState: AppState) -> Set<String> {
        // Rule 1: If selectedTopicID != nil, use only that topic (e.g. user tapped a category)
        if let topicID = appState.selectedTopicID {
            print("🔍 FactRepository: Using selectedTopicID filter: \(topicID)")
            return [topicID]
        }
        
        // Rule 2: Non-premium users can only have General — ignore stored preferences
        if !appState.isPremium {
            print("🔍 FactRepository: Non-premium — General only")
            return Self.generalTopicIDs
        }
        
        // Rule 3: Premium — use selected interests, or default to general
        if !appState.selectedInterestTopicIDs.isEmpty {
            print("🔍 FactRepository: Using selectedInterestTopicIDs: \(appState.selectedInterestTopicIDs)")
            return appState.selectedInterestTopicIDs
        }
        print("🔍 FactRepository: No filters - default to general")
        return Self.generalTopicIDs
    }
    
    /// Filters facts based on AppState rules
    /// - Parameters:
    ///   - facts: Array of Fact objects from FactManager
    ///   - appState: Current app state with filtering preferences
    /// - Returns: Filtered array of facts
    func getFilteredFacts(facts: [Fact], appState: AppState) -> [Fact] {
        // Get allowed topic IDs
        let allowedTopicIDs = getAllowedTopicIDs(from: appState)
        
        print("🔍 FactRepository: Filtering \(facts.count) facts")
        print("   - selectedTopicID: \(appState.selectedTopicID ?? "nil")")
        print("   - selectedInterestTopicIDs: \(appState.selectedInterestTopicIDs)")
        print("   - allowedTopicIDs: \(allowedTopicIDs)")
        
        // Exclude facts with no category tag
        let withCategory = facts.filter { fact in
            !fact.category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        
        // Only include facts that have a known category in the app (so we can show a visual label/icon)
        let withKnownCategory = withCategory.filter { fact in
            let trimmed = fact.category.trimmingCharacters(in: .whitespacesAndNewlines)
            let hasLabel = DynamicCategoryManager.shared.getTopicID(for: trimmed) != nil
            if !hasLabel {
                print("   ⚠️ Excluding fact '\(fact.text.prefix(30))...' - no visual category label for '\(fact.category)'")
            }
            return hasLabel
        }
        
        // Filter facts by topic (allowedTopicIDs is always a set now; default = general)
        let filteredFacts = withKnownCategory.filter { fact in
            guard let topicID = mapCategoryToTopicID(fact.category) else {
                return false
            }
            let include = allowedTopicIDs.contains(topicID)
            if !include {
                print("   ⚠️ Excluding fact '\(fact.text.prefix(30))...' - category '\(fact.category)' -> topicID '\(topicID)' not in allowed set")
            }
            return include
        }
        
        print("🔍 FactRepository: After filtering, have \(filteredFacts.count) facts")
        
        // Note: Subtopic filtering is not applied to regular facts since they don't have subtopic info
        // User facts (FactItem) have subtopicID and are filtered in getFilteredUserFacts()
        
        return filteredFacts
    }
    
    /// Filters user-created facts (FactItem) based on AppState rules
    /// - Parameters:
    ///   - userFacts: Array of FactItem objects from AppState
    ///   - appState: Current app state with filtering preferences
    /// - Returns: Filtered array of FactItem objects
    func getFilteredUserFacts(userFacts: [FactItem], appState: AppState) -> [FactItem] {
        let allowedTopicIDs = getAllowedTopicIDs(from: appState)
        var filteredUserFacts = userFacts.filter { factItem in
            return allowedTopicIDs.contains(factItem.topicID)
        }
        
        // Apply subtopic filter if selectedSubtopicID is set
        if let subtopicID = appState.selectedSubtopicID {
            filteredUserFacts = filteredUserFacts.filter { factItem in
                // Include if subtopic matches, or if fact has no subtopic (nil)
                return factItem.subtopicID == subtopicID || factItem.subtopicID == nil
            }
        }
        
        return filteredUserFacts
    }
    
    /// Converts a FactItem to a Fact for display
    /// - Parameter factItem: The FactItem to convert
    /// - Returns: A Fact object
    private func factItemToFact(_ factItem: FactItem) -> Fact {
        Fact(
            id: factItem.id,
            text: factItem.text,
            category: DynamicCategoryManager.shared.categories.first(where: { $0.topicID == factItem.topicID })?.name ?? "General",
            tags: [],
            source: factItem.source,
            backgroundStyle: nil,
            likeCount: nil,
            userCreated: factItem.isUserCreated
        )
    }
    
    /// Gets all filtered facts (Supabase facts and user-created) for the home feed.
    /// General category is the default; facts without a category label are never included.
    func getHomeFeedFacts(facts: [Fact], appState: AppState) -> [Fact] {
        var filteredFacts: [Fact] = []
        
        // Remove any facts that have no category label (safety net)
        let factsWithCategory = facts.filter { fact in
            !fact.category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        
        // Get filtered Supabase facts (default feed = General)
        var supabaseFacts = getFilteredFacts(facts: factsWithCategory, appState: appState)
        
        // Fallback: if filter gave 0 facts, show general category (only facts with a known visual label)
        if supabaseFacts.isEmpty {
            supabaseFacts = factsWithCategory.filter { fact in
                let trimmed = fact.category.trimmingCharacters(in: .whitespacesAndNewlines)
                guard let topicID = DynamicCategoryManager.shared.getTopicID(for: trimmed) else { return false }
                return Self.generalTopicIDs.contains(topicID)
            }
        }
        filteredFacts.append(contentsOf: supabaseFacts)
        
        // Get filtered user facts and convert to Fact format
        let filteredUserFacts = getFilteredUserFacts(userFacts: appState.userFacts, appState: appState)
        
        // Convert user FactItems to Facts and add to results
        for factItem in filteredUserFacts {
            filteredFacts.append(factItemToFact(factItem))
        }
        
        return filteredFacts
    }
    
    /// Gets home feed facts grouped by topic ID. Used for premium multi-topic home feed (alternate by category, exhaust per category).
    /// Same filtering as getHomeFeedFacts; result is grouped by mapCategoryToTopicID(fact.category). Facts that map to nil are dropped.
    func getHomeFeedFactsGroupedByTopic(facts: [Fact], appState: AppState) -> [String: [Fact]] {
        let flat = getHomeFeedFacts(facts: facts, appState: appState)
        var grouped: [String: [Fact]] = [:]
        for fact in flat {
            guard let topicID = mapCategoryToTopicID(fact.category) else { continue }
            grouped[topicID, default: []].append(fact)
        }
        return grouped
    }
    
    /// Resolves a fact by ID from Supabase facts or user facts
    /// - Parameters:
    ///   - id: The fact ID to look up
    ///   - appState: Current app state
    /// - Returns: FactItem if found, nil otherwise
    func fact(by id: String, appState: AppState) -> FactItem? {
        // First check user facts
        if let userFact = appState.userFacts.first(where: { $0.id == id }) {
            return userFact
        }
        
        // Then check Supabase facts from FactManager
        if let supabaseFact = FactManager.shared.facts.first(where: { $0.id == id }) {
            let topicID = mapCategoryToTopicID(supabaseFact.category)
            return FactItem(
                id: supabaseFact.id,
                topicID: topicID ?? "did-you-know",
                subtopicID: nil,
                text: supabaseFact.text,
                source: supabaseFact.source,
                isUserCreated: false,
                createdAt: Date()
            )
        }
        
        return nil
    }
    
    /// Resolves a fact by ID from a facts array
    /// - Parameters:
    ///   - id: The fact ID to look up
    ///   - facts: Array of Fact objects to search
    ///   - appState: Current app state
    /// - Returns: FactItem if found, nil otherwise
    func fact(by id: String, from facts: [Fact], appState: AppState) -> FactItem? {
        // First check user facts
        if let userFact = appState.userFacts.first(where: { $0.id == id }) {
            return userFact
        }
        
        // Then check regular facts
        if let fact = facts.first(where: { $0.id == id }) {
            // Convert Fact to FactItem
            let topicID = mapCategoryToTopicID(fact.category) ?? "did-you-know"
            return FactItem(
                id: fact.id,
                topicID: topicID,
                subtopicID: nil,
                text: fact.text,
                source: fact.source,
                isUserCreated: fact.userCreated ?? false,
                createdAt: Date() // Facts don't have createdAt, use current date
            )
        }
        
        return nil
    }
}

