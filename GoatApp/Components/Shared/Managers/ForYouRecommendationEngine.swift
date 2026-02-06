//
//  ForYouRecommendationEngine.swift
//  GoatApp
//
//  Generates personalized "For You" recommendations based on user interests
//

import Foundation

@MainActor
public final class ForYouRecommendationEngine {
    public static let shared = ForYouRecommendationEngine()
    
    private init() {}
    
    // MARK: - Public Methods
    
    /// Get personalized facts for user based on interests
    public func getForYouFacts(
        interests: [String],
        limit: Int = 20
    ) async throws -> [FactRow] {
        return try await FactService.shared.getForYouFacts(interests: interests, limit: limit)
    }
    
    /// Get trending facts (time-weighted engagement)
    public func getTrendingFacts(limit: Int = 50) async throws -> [FactRow] {
        return try await FactService.shared.getTrendingFacts(limit: limit)
    }
    
    /// Get top addictive facts
    public func getTopAddictiveFacts(limit: Int = 100) async throws -> [FactRow] {
        return try await FactService.shared.getTopAddictiveFacts(limit: limit)
    }
    
    /// Get rarest facts
    public func getRarestFacts(limit: Int = 100) async throws -> [FactRow] {
        return try await FactService.shared.getRarestFacts(limit: limit)
    }
    
    /// Get personalized "For You" categories based on user interests
    /// - Parameters:
    ///   - interests: Array of topic IDs that the user is interested in
    ///   - limit: Maximum number of categories to return
    /// - Returns: Array of DynamicCategory objects matching user interests
    public func getForYouCategories(interests: [String], limit: Int = 10) -> [DynamicCategory] {
        return DynamicCategoryManager.shared.getForYouCategories(interests: interests, limit: limit)
    }
    
    /// Get personalized recommendations combining interests, trending, and addictiveness
    public func getPersonalizedRecommendations(
        interests: [String],
        includeTrending: Bool = true,
        includeAddictive: Bool = true,
        limit: Int = 20
    ) async throws -> [FactRow] {
        var allFacts: [FactRow] = []
        
        // Get For You facts (interest-based)
        let forYouFacts = try await getForYouFacts(interests: interests, limit: limit / 2)
        allFacts.append(contentsOf: forYouFacts)
        
        // Add trending facts if requested
        if includeTrending && allFacts.count < limit {
            let trendingFacts = try await getTrendingFacts(limit: limit / 4)
            allFacts.append(contentsOf: trendingFacts)
        }
        
        // Add addictive facts if requested
        if includeAddictive && allFacts.count < limit {
            let addictiveFacts = try await getTopAddictiveFacts(limit: limit / 4)
            allFacts.append(contentsOf: addictiveFacts)
        }
        
        // Remove duplicates and limit
        var seenIds: Set<UUID> = []
        var uniqueFacts: [FactRow] = []
        
        for fact in allFacts {
            if !seenIds.contains(fact.id) {
                seenIds.insert(fact.id)
                uniqueFacts.append(fact)
                if uniqueFacts.count >= limit {
                    break
                }
            }
        }
        
        return uniqueFacts
    }
}

