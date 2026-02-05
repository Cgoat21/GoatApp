//
//  FactRepository.swift
//  GoatApp
//
//  Repository for filtering facts based on interest categories and topic filters
//

import Foundation

class FactRepository {
    static let shared = FactRepository()
    
    /// Built-in facts loaded from bundled JSON files
    private var builtInFacts: [FactItem] = []
    
    private init() {
        loadFromBundle()
    }
    
    /// Loads facts from bundled JSON files and runs diagnostics
    func reloadFromBundle() {
        loadFromBundle()
    }
    
    /// Internal method to load facts from bundle and run diagnostics
    private func loadFromBundle() {
        // Load built-in facts from bundled JSON files
        builtInFacts = BundleFactsLoader.loadAllFacts()
        
        // Run diagnostics on loaded facts
        let issues = ContentDiagnostics.validate(facts: builtInFacts)
        if !issues.isEmpty {
            print("\n🔍 Content Diagnostics Issues Found:")
            for issue in issues {
                print("   \(issue)")
            }
        } else {
            print("✅ Content Diagnostics: No issues found")
        }
        
        // Print summary statistics
        ContentDiagnostics.printSummary(facts: builtInFacts)
    }
    
    /// Maps Fact.category string to topic ID from TopicsCatalog
    /// - Parameter category: The category string from Fact
    /// - Returns: The corresponding topic ID, or nil if no match
    func mapCategoryToTopicID(_ category: String) -> String? {
        let normalized = category.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Map common category names to topic IDs
        let categoryMap: [String: String] = [
            "animals": "animals",
            "animal": "animals",
            "science": "science",
            "space": "space",
            "technology": "technology",
            "tech": "technology",
            "human body": "human-body",
            "humanbody": "human-body",
            "body": "human-body",
            "psychology": "psychology",
            "mind": "psychology",
            "ocean": "ocean",
            "sea": "ocean",
            "dinosaurs": "dinosaurs",
            "dinosaur": "dinosaurs",
            "nature": "nature",
            "weather": "weather",
            "history": "history",
            "ancient civilizations": "ancient-civilizations",
            "ancient": "ancient-civilizations",
            "geography": "geography",
            "countries": "countries-cultures",
            "cultures": "countries-cultures",
            "money": "money",
            "finance": "money",
            "business": "business",
            "economics": "economics",
            "cars": "cars",
            "car": "cars",
            "aviation": "aviation",
            "sports": "sports",
            "food": "food",
            "art": "art-design",
            "design": "art-design",
            "music": "music",
            "movies": "movies",
            "film": "movies",
            "religion": "religion-belief",
            "belief": "religion-belief",
            "philosophy": "philosophy",
            "weird": "weird-facts",
            "weird facts": "weird-facts",
            "did you know": "did-you-know",
            "didyouknow": "did-you-know",
            "general": "did-you-know",
            "trivia": "did-you-know",
            "math": "science",
            "mathematics": "science"
        ]
        
        // Direct match
        if let topicID = categoryMap[normalized] {
            return topicID
        }
        
        // Partial match (e.g., "Food & Nutrition" contains "food")
        for (key, topicID) in categoryMap {
            if normalized.contains(key) || key.contains(normalized) {
                return topicID
            }
        }
        
        // Default to "did-you-know" for unmapped categories
        return "did-you-know"
    }
    
    /// Gets the allowed topic IDs based on AppState filtering rules
    /// - Parameter appState: The current app state
    /// - Returns: Set of allowed topic IDs, or nil if all topics are allowed
    private func getAllowedTopicIDs(from appState: AppState) -> Set<String>? {
        // Rule 1: If selectedTopicID != nil, use only that topic (topic override)
        if let topicID = appState.selectedTopicID {
            return [topicID]
        }
        
        // Rule 2: If selectedInterestTopicIDs is NOT empty, use those
        if !appState.selectedInterestTopicIDs.isEmpty {
            return appState.selectedInterestTopicIDs
        }
        
        // Rule 3: Else, all topics are allowed (return nil to indicate no restriction)
        return nil
    }
    
    /// Filters facts based on AppState rules
    /// - Parameters:
    ///   - facts: Array of Fact objects from FactManager
    ///   - appState: Current app state with filtering preferences
    /// - Returns: Filtered array of facts
    func getFilteredFacts(facts: [Fact], appState: AppState) -> [Fact] {
        // Get allowed topic IDs
        let allowedTopicIDs = getAllowedTopicIDs(from: appState)
        
        // Filter facts by topic
        let filteredFacts = facts.filter { fact in
            guard let topicID = mapCategoryToTopicID(fact.category) else {
                // If we can't map the category, include it only if all topics are allowed
                return allowedTopicIDs == nil
            }
            
            // If all topics are allowed, include this fact
            guard let allowed = allowedTopicIDs else {
                return true
            }
            
            // Check if this fact's topic is in the allowed set
            return allowed.contains(topicID)
        }
        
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
        // Get allowed topic IDs
        let allowedTopicIDs = getAllowedTopicIDs(from: appState)
        
        // Filter user facts by topic
        var filteredUserFacts = userFacts.filter { factItem in
            // If all topics are allowed, include this fact
            guard let allowed = allowedTopicIDs else {
                return true
            }
            
            // Check if this fact's topic is in the allowed set
            return allowed.contains(factItem.topicID)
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
            category: TopicsCatalog.topic(withID: factItem.topicID)?.title ?? "General",
            tags: [],
            author: nil,
            source: factItem.source,
            backgroundStyle: nil,
            likeCount: nil,
            userCreated: factItem.isUserCreated
        )
    }
    
    /// Gets all filtered facts (both built-in and user-created) for the home feed
    /// - Parameters:
    ///   - facts: Array of Fact objects from FactManager (legacy support, may be empty)
    ///   - appState: Current app state with filtering preferences
    /// - Returns: Combined array of filtered facts ready for display
    func getHomeFeedFacts(facts: [Fact], appState: AppState) -> [Fact] {
        var filteredFacts: [Fact] = []
        
        // Get filtered built-in facts from bundled JSON
        let filteredBuiltInFacts = getFilteredUserFacts(userFacts: builtInFacts, appState: appState)
        
        // Convert built-in FactItems to Facts
        for factItem in filteredBuiltInFacts {
            filteredFacts.append(factItemToFact(factItem))
        }
        
        // Get filtered user facts and convert to Fact format
        let filteredUserFacts = getFilteredUserFacts(userFacts: appState.userFacts, appState: appState)
        
        // Convert user FactItems to Facts and add to results
        for factItem in filteredUserFacts {
            filteredFacts.append(factItemToFact(factItem))
        }
        
        // Also include legacy facts if provided (for backward compatibility)
        let filteredLegacyFacts = getFilteredFacts(facts: facts, appState: appState)
        filteredFacts.append(contentsOf: filteredLegacyFacts)
        
        return filteredFacts
    }
    
    /// Resolves a fact by ID from built-in facts or user facts
    /// - Parameters:
    ///   - id: The fact ID to look up
    ///   - appState: Current app state
    /// - Returns: FactItem if found, nil otherwise
    func fact(by id: String, appState: AppState) -> FactItem? {
        // First check user facts
        if let userFact = appState.userFacts.first(where: { $0.id == id }) {
            return userFact
        }
        
        // Then check built-in facts from bundled JSON
        if let builtInFact = builtInFacts.first(where: { $0.id == id }) {
            return builtInFact
        }
        
        return nil
    }
    
    /// Gets all built-in facts (for diagnostics/testing)
    /// - Returns: Array of all built-in facts
    func getAllBuiltInFacts() -> [FactItem] {
        return builtInFacts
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

