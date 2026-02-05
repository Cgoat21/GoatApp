//
//  BundleFactsLoader.swift
//  GoatApp
//
//  Loads bundled fact JSON files and converts them to FactItem array
//

import Foundation

/// Loader for bundled fact JSON files
enum BundleFactsLoader {
    /// Hardcoded list of fact file names (without .json extension)
    private static let factFileNames = [
        "facts_science",
        "facts_animals",
        "facts_money",
        "facts_history",
        "facts_cars"
    ]
    
    /// Loads all bundled fact files and converts them to FactItem array
    /// - Returns: Array of all facts from all bundled JSON files
    static func loadAllFacts() -> [FactItem] {
        var allFacts: [FactItem] = []
        let decoder = JSONDecoder()
        
        for fileName in factFileNames {
            do {
                // Load data from bundle
                guard let url = Bundle.main.url(forResource: fileName, withExtension: "json") else {
                    print("⚠️ Could not find bundle file: \(fileName).json")
                    continue
                }
                
                let data = try Data(contentsOf: url)
                
                // Decode JSON array to [FactJSONDTO]
                let dtos = try decoder.decode([FactJSONDTO].self, from: data)
                
                // Map DTOs to FactItems
                let facts = dtos.map { $0.toFactItem() }
                allFacts.append(contentsOf: facts)
                
                print("✅ Loaded \(facts.count) facts from \(fileName).json")
                
            } catch {
                // Log error but don't crash - skip this file
                print("⚠️ Failed to load facts from \(fileName).json: \(error.localizedDescription)")
                if let decodingError = error as? DecodingError {
                    print("   Decoding error details: \(decodingError)")
                }
                continue
            }
        }
        
        print("📦 Total facts loaded: \(allFacts.count)")
        return allFacts
    }
}

