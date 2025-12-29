//
//  WidgetFactLoader.swift
//  GoatAppWidget
//
//  Loads and filters facts for the widget based on user interests
//

import Foundation

/// Loader for widget facts that respects user interests
enum WidgetFactLoader {
    /// Hardcoded list of fact file names (must match BundleFactsLoader)
    private static let factFileNames = [
        "facts_science",
        "facts_animals",
        "facts_money",
        "facts_history",
        "facts_cars"
    ]
    
    /// Loads all bundled facts and filters them based on user interests
    /// - Returns: Array of facts that match the user's selected interests (or all facts if interests are empty)
    static func loadFilteredFacts() -> [FactItem] {
        // Load all facts from bundle
        let allFacts = loadAllFacts()
        
        // Get user's selected interests from shared storage
        let selectedInterests = SharedStorage.loadSelectedInterests()
        
        // Filter facts based on interests
        if selectedInterests.isEmpty {
            // Empty interests = show all topics
            return allFacts
        } else {
            // Only show facts from selected interest topics
            return allFacts.filter { selectedInterests.contains($0.topicID) }
        }
    }
    
    /// Loads all bundled fact files and converts them to FactItem array
    /// - Returns: Array of all facts from all bundled JSON files
    private static func loadAllFacts() -> [FactItem] {
        var allFacts: [FactItem] = []
        let decoder = JSONDecoder()
        
        for fileName in factFileNames {
            do {
                // Load data from bundle
                guard let url = Bundle.main.url(forResource: fileName, withExtension: "json") else {
                    print("⚠️ [Widget] Could not find bundle file: \(fileName).json")
                    continue
                }
                
                let data = try Data(contentsOf: url)
                
                // Decode JSON array to [FactJSONDTO]
                let dtos = try decoder.decode([FactJSONDTO].self, from: data)
                
                // Map DTOs to FactItems
                let facts = dtos.map { $0.toFactItem() }
                allFacts.append(contentsOf: facts)
                
            } catch {
                // Log error but don't crash - skip this file
                print("⚠️ [Widget] Failed to load facts from \(fileName).json: \(error.localizedDescription)")
                continue
            }
        }
        
        return allFacts
    }
    
    /// Selects a random fact from the filtered facts, avoiding the last shown fact
    /// - Returns: A random FactItem, or nil if no facts are available
    static func selectRandomFact() -> FactItem? {
        let filteredFacts = loadFilteredFacts()
        
        guard !filteredFacts.isEmpty else {
            print("⚠️ [Widget] No facts available after filtering")
            return nil
        }
        
        // Get last shown fact ID to avoid immediate repeats
        let lastFactID = SharedStorage.loadLastWidgetFactID()
        
        // Filter out the last fact if there are other options
        let availableFacts: [FactItem]
        if let lastID = lastFactID, filteredFacts.count > 1 {
            availableFacts = filteredFacts.filter { $0.id != lastID }
        } else {
            availableFacts = filteredFacts
        }
        
        // Select random fact
        guard let randomFact = availableFacts.randomElement() else {
            // Fallback to any fact if filtering removed all options
            return filteredFacts.randomElement()
        }
        
        // Save the selected fact ID
        SharedStorage.saveLastWidgetFactID(randomFact.id)
        
        return randomFact
    }
}

