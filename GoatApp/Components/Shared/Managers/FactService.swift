//
//  FactService.swift
//  GoatApp
//
//  Service for fetching facts from Supabase database
//

import Foundation
#if canImport(Supabase)
import Supabase
#endif

/// Service for fetching facts from Supabase
@MainActor
public final class FactService {
    public static let shared = FactService()
    
    private var client: SupabaseClient? {
        #if canImport(Supabase)
        return SupabaseClientProvider.shared.client
        #else
        return nil
        #endif
    }
    
    private init() {}
    
    // MARK: - Fetch Facts
    
    /// Fetches all unique categories from Supabase
    public func fetchAllCategories() async throws -> [String] {
        #if canImport(Supabase)
        guard let client = client else {
            print("❌ FactService.fetchAllCategories: Supabase client is nil")
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        print("📡 FactService.fetchAllCategories: Starting query...")
        
        // Use a distinct query to get unique categories
        struct CategoryResult: Codable {
            let category: String?
        }
        
        do {
            // Try with is_active filter first
            let response: [CategoryResult] = try await client
                .from("facts")
                .select("category")
                .eq("is_active", value: true)
                .execute()
                .value
            
            print("✅ FactService.fetchAllCategories: Got \(response.count) results with is_active filter")
            
            // Extract unique, non-nil categories
            let categories = Set(response.compactMap { $0.category })
            let uniqueCategories = Array(categories).sorted()
            print("✅ FactService.fetchAllCategories: Found \(uniqueCategories.count) unique categories: \(uniqueCategories.joined(separator: ", "))")
            return uniqueCategories
        } catch {
            print("⚠️ FactService.fetchAllCategories: Query with is_active filter failed: \(error)")
            print("   Trying without is_active filter as fallback...")
            
            // Fallback: try without is_active filter (RLS should handle it)
            do {
                let response: [CategoryResult] = try await client
                    .from("facts")
                    .select("category")
                    .execute()
                    .value
                
                print("✅ FactService.fetchAllCategories: Got \(response.count) results without filter")
                
                // Extract unique, non-nil categories
                let categories = Set(response.compactMap { $0.category })
                let uniqueCategories = Array(categories).sorted()
                print("✅ FactService.fetchAllCategories: Found \(uniqueCategories.count) unique categories: \(uniqueCategories.joined(separator: ", "))")
                return uniqueCategories
            } catch {
                print("❌ FactService.fetchAllCategories: Fallback query also failed: \(error)")
                throw error
            }
        }
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Fetches fact count per category
    public func fetchCategoryCounts() async throws -> [String: Int] {
        #if canImport(Supabase)
        guard let client = client else {
            print("❌ FactService.fetchCategoryCounts: Supabase client is nil")
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        print("📡 FactService.fetchCategoryCounts: Starting query...")
        
        // Use a simple struct that only has category field
        struct CategoryOnlyResult: Codable {
            let category: String?
        }
        
        do {
            // Get all active facts with categories
            let response: [CategoryOnlyResult] = try await client
                .from("facts")
                .select("category")
                .eq("is_active", value: true)
                .execute()
                .value
            
            print("✅ FactService.fetchCategoryCounts: Got \(response.count) facts")
            
            // Count facts per category
            var counts: [String: Int] = [:]
            for result in response {
                let category = result.category ?? "General"
                counts[category, default: 0] += 1
            }
            
            print("✅ FactService.fetchCategoryCounts: Counted \(counts.count) categories")
            return counts
        } catch {
            print("⚠️ FactService.fetchCategoryCounts: Query with is_active filter failed: \(error)")
            print("   Trying without is_active filter as fallback...")
            
            // Fallback: try without is_active filter
            do {
                let response: [CategoryOnlyResult] = try await client
                    .from("facts")
                    .select("category")
                    .execute()
                    .value
                
                print("✅ FactService.fetchCategoryCounts: Got \(response.count) facts without filter")
                
                // Count facts per category
                var counts: [String: Int] = [:]
                for result in response {
                    let category = result.category ?? "General"
                    counts[category, default: 0] += 1
                }
                
                print("✅ FactService.fetchCategoryCounts: Counted \(counts.count) categories")
                return counts
            } catch {
                print("❌ FactService.fetchCategoryCounts: Fallback query also failed: \(error)")
                // Return empty dictionary instead of throwing - don't block category loading
                print("⚠️ FactService.fetchCategoryCounts: Returning empty counts to allow categories to load")
                return [:]
            }
        }
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Fetches category metadata from category_metadata table
    public func fetchCategoryMetadata() async throws -> [CategoryMetadataRow] {
        #if canImport(Supabase)
        guard let client = client else {
            print("❌ FactService.fetchCategoryMetadata: Supabase client is nil")
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        print("📡 FactService.fetchCategoryMetadata: Starting query...")
        
        do {
            let response: [CategoryMetadataRow] = try await client
                .from("category_metadata")
                .select()
                .order("display_order", ascending: true)
                .order("category_name", ascending: true)
                .execute()
                .value
            
            print("✅ FactService.fetchCategoryMetadata: Fetched \(response.count) category metadata records")
            return response
        } catch {
            print("❌ FactService.fetchCategoryMetadata: Failed to fetch metadata: \(error)")
            throw error
        }
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Fetches trending categories using the get_trending_categories function
    /// Returns empty array if function doesn't exist or fails - non-blocking
    public func fetchTrendingCategories(limit: Int = 10) async throws -> [CategoryMetadataRow] {
        #if canImport(Supabase)
        guard let client = client else {
            print("❌ FactService.fetchTrendingCategories: Supabase client is nil")
            // Return empty array instead of throwing - don't block category loading
            return []
        }
        
        print("📡 FactService.fetchTrendingCategories: Starting query with limit \(limit)...")
        
        do {
            // Call the RPC function
            struct TrendingCategoryResult: Codable {
                let categoryName: String
                let topicID: String
                let iconName: String
                let isPremium: Bool
                let isFeatured: Bool
                let factCount: Int64?
                let recentViews: Int64?
                let recentLikes: Int64?
                let trendingScore: Double?
                
                enum CodingKeys: String, CodingKey {
                    case categoryName = "category_name"
                    case topicID = "topic_id"
                    case iconName = "icon_name"
                    case isPremium = "is_premium"
                    case isFeatured = "is_featured"
                    case factCount = "fact_count"
                    case recentViews = "recent_views"
                    case recentLikes = "recent_likes"
                    case trendingScore = "trending_score"
                }
            }
            
            let response: [TrendingCategoryResult] = try await client
                .rpc("get_trending_categories", params: ["limit_count": limit])
                .execute()
                .value
            
            // Convert to CategoryMetadataRow
            let metadata: [CategoryMetadataRow] = response.map { result in
                CategoryMetadataRow(
                    categoryName: result.categoryName,
                    topicID: result.topicID,
                    iconName: result.iconName,
                    isPremium: result.isPremium,
                    isFeatured: result.isFeatured,
                    displayOrder: 0 // Not returned by function
                )
            }
            
            print("✅ FactService.fetchTrendingCategories: Fetched \(metadata.count) trending categories")
            return metadata
        } catch {
            print("⚠️ FactService.fetchTrendingCategories: RPC call failed (function may not exist yet): \(error)")
            // Return empty array instead of throwing - don't block category loading
            // Trending will be populated later when engagement data is available
            print("⚠️ FactService.fetchTrendingCategories: Returning empty array to allow categories to load")
            return []
        }
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Fetches all facts from Supabase
    public func fetchAllFacts() async throws -> [FactRow] {
        #if canImport(Supabase)
        guard let client = client else {
            print("❌ FactService: Supabase client is nil")
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        print("📡 FactService: Fetching facts from 'facts' table...")
        do {
            let response: [FactRow] = try await client
                .from("facts")
                .select()
                .order("created_at", ascending: false)
                .execute()
                .value
            
            print("✅ FactService: Successfully fetched \(response.count) facts")
            return response
        } catch {
            print("❌ FactService: Error fetching facts: \(error)")
            throw error
        }
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Fetches facts by category
    public func fetchFactsByCategory(_ category: String) async throws -> [FactRow] {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        let response: [FactRow] = try await client
            .from("facts")
            .select()
            .eq("category", value: category)
            .order("created_at", ascending: false)
            .execute()
            .value
        
        return response
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Fetches sample facts from a category (random selection)
    /// - Parameters:
    ///   - category: The category name to fetch facts from
    ///   - limit: Maximum number of facts to return (default: 5)
    /// - Returns: Array of FactRow objects, randomly selected from the category
    public func getSampleFacts(category: String, limit: Int = 5) async throws -> [FactRow] {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        // First, get all facts from the category
        let allFacts: [FactRow] = try await client
            .from("facts")
            .select()
            .eq("category", value: category)
            .eq("is_active", value: true)
            .execute()
            .value
        
        // If we have fewer facts than requested, return all
        guard allFacts.count > limit else {
            return allFacts.shuffled()
        }
        
        // Randomly select the requested number of facts
        return Array(allFacts.shuffled().prefix(limit))
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Fetches a random fact
    public func fetchRandomFact() async throws -> FactRow? {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        // Get total count
        let countResponse: [FactRow] = try await client
            .from("facts")
            .select("id")
            .execute()
            .value
        
        guard !countResponse.isEmpty else { return nil }
        
        // Get random fact
        let randomIndex = Int.random(in: 0..<countResponse.count)
        let randomID = countResponse[randomIndex].id
        
        let response: [FactRow] = try await client
            .from("facts")
            .select()
            .eq("id", value: randomID.uuidString)
            .execute()
            .value
        
        return response.first
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Bulk inserts facts into Supabase
    public func bulkInsertFacts(_ facts: [BulkFactInput]) async throws -> Int {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        // Convert to SupabaseFactInsert structs
        let factInserts = facts.map { fact in
            SupabaseFactInsert(
                text: fact.text,
                category: fact.category,
                subcategory: fact.subcategory,
                era: fact.era,
                region: fact.region,
                noveltyScore: fact.noveltyScore,
                difficulty: fact.difficulty,
                tags: fact.tags,
                source: fact.source,
                isActive: fact.isActive,
                reviewStatus: fact.reviewStatus
            )
        }
        
        _ = try await client
            .from("facts")
            .insert(factInserts)
            .execute()
        
        return facts.count
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    // MARK: - Engagement Tracking
    
    /// Track a fact view
    public func trackFactView(factId: UUID) {
        EngagementTracker.shared.trackView(factId: factId)
    }
    
    /// Track a fact share
    public func trackFactShare(factId: UUID) {
        EngagementTracker.shared.trackShare(factId: factId)
    }
    
    /// Track a click on a related fact
    public func trackRelatedFactClick(factId: UUID) {
        EngagementTracker.shared.trackRelatedFactClick(factId: factId)
    }
    
    // MARK: - Trending & Recommendations
    
    /// Fetches trending facts
    public func getTrendingFacts(limit: Int = 50) async throws -> [FactRow] {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        let response: [FactRow] = try await client
            .from("trending_facts")
            .select()
            .limit(limit)
            .execute()
            .value
        
        return response
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Fetches personalized "For You" facts based on user interests
    public func getForYouFacts(interests: [String], limit: Int = 20) async throws -> [FactRow] {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        // Query facts_with_metrics view
        // If interests provided, we'll filter in Swift for simplicity
        let allFacts: [FactRow] = try await client
            .from("facts_with_metrics")
            .select()
            .eq("is_active", value: true)
            .order("addictiveness_score", ascending: false)
            .order("trending_score", ascending: false)
            .limit(limit * 2) // Get more to filter
            .execute()
            .value
        
        // Filter by interests if provided
        var filteredFacts = allFacts
        if !interests.isEmpty {
            let interestCategories = Set(interests.map { $0.capitalized })
            filteredFacts = allFacts.filter { fact in
                if let category = fact.category {
                    return interestCategories.contains(category)
                }
                return false
            }
        }
        
        // Return limited results
        return Array(filteredFacts.prefix(limit))
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Fetches top addictive facts
    public func getTopAddictiveFacts(limit: Int = 100) async throws -> [FactRow] {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        let response: [FactRow] = try await client
            .from("top_addictive_facts")
            .select()
            .limit(limit)
            .execute()
            .value
        
        return response
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Fetches rarest facts
    public func getRarestFacts(limit: Int = 100) async throws -> [FactRow] {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        let response: [FactRow] = try await client
            .from("rarest_facts")
            .select()
            .limit(limit)
            .execute()
            .value
        
        return response
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    // MARK: - Fact Submissions
    
    /// Submit a user-contributed fact
    public func submitFact(
        text: String,
        category: String?,
        subcategory: String?,
        tags: [String]?,
        sourceUrl: String?,
        submittedBy: UUID?
    ) async throws -> FactSubmissionRow {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        let submission = FactSubmissionRow(
            id: UUID(),
            text: text,
            category: category,
            subcategory: subcategory,
            tags: tags,
            sourceUrl: sourceUrl,
            submittedBy: submittedBy,
            submissionStatus: "pending"
        )
        
        let response: [FactSubmissionRow] = try await client
            .from("fact_submissions")
            .insert(submission)
            .select()
            .execute()
            .value
        
        return response.first ?? submission
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    // MARK: - Fact Flags
    
    /// Flag a fact for moderation
    public func flagFact(
        factId: UUID,
        flagType: String,
        flagReason: String?,
        reportedBy: UUID?
    ) async throws -> FactFlagRow {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        let flag = FactFlagRow(
            id: UUID(),
            factId: factId,
            flagType: flagType,
            flagReason: flagReason,
            reportedBy: reportedBy,
            status: "pending"
        )
        
        let response: [FactFlagRow] = try await client
            .from("fact_flags")
            .insert(flag)
            .select()
            .execute()
            .value
        
        return response.first ?? flag
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    // MARK: - Fact Versions
    
    /// Get version history for a fact
    public func getFactVersions(factId: UUID) async throws -> [FactVersionRow] {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        let response: [FactVersionRow] = try await client
            .from("fact_versions")
            .select()
            .eq("fact_id", value: factId.uuidString)
            .order("version_number", ascending: false)
            .execute()
            .value
        
        return response
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    // MARK: - Fact Sequences
    
    /// Get all fact sequences
    public func getFactSequences(category: String? = nil) async throws -> [FactSequenceRow] {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        var query = client
            .from("fact_sequences")
            .select()
            .eq("is_public", value: true)
        
        if let category = category {
            query = query.eq("category", value: category)
        }
        
        let response: [FactSequenceRow] = try await query
            .order("created_at", ascending: false)
            .execute()
            .value
        
        return response
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Get facts in a sequence
    public func getSequenceFacts(sequenceId: UUID) async throws -> [FactRow] {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        // First get sequence items
        struct SequenceItem: Codable {
            let factId: UUID
            let orderIndex: Int
            
            enum CodingKeys: String, CodingKey {
                case factId = "fact_id"
                case orderIndex = "order_index"
            }
        }
        
        let items: [SequenceItem] = try await client
            .from("fact_sequence_items")
            .select()
            .eq("sequence_id", value: sequenceId.uuidString)
            .order("order_index", ascending: true)
            .execute()
            .value
        
        // Then fetch facts in order
        var facts: [FactRow] = []
        for item in items {
            let factResponse: [FactRow] = try await client
                .from("facts")
                .select()
                .eq("id", value: item.factId.uuidString)
                .execute()
                .value
            
            if let fact = factResponse.first {
                facts.append(fact)
            }
        }
        
        return facts
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    // MARK: - Related Facts
    
    /// Get related facts for a given fact
    public func getRelatedFacts(factId: UUID, limit: Int = 5) async throws -> [FactRow] {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        // Get relationships
        let relationships: [FactRelationshipRow] = try await client
            .from("fact_relationships")
            .select()
            .eq("source_fact_id", value: factId.uuidString)
            .order("click_count", ascending: false)
            .limit(limit)
            .execute()
            .value
        
        // Fetch related facts
        var facts: [FactRow] = []
        for relationship in relationships {
            let factResponse: [FactRow] = try await client
                .from("facts")
                .select()
                .eq("id", value: relationship.targetFactId.uuidString)
                .execute()
                .value
            
            if let fact = factResponse.first {
                facts.append(fact)
            }
        }
        
        return facts
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
    
    /// Create a relationship between two facts
    public func createFactRelationship(
        sourceFactId: UUID,
        targetFactId: UUID,
        relationshipType: String = "related",
        strength: Int = 5
    ) async throws -> FactRelationshipRow {
        #if canImport(Supabase)
        guard let client = client else {
            throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not configured"])
        }
        
        let relationship = FactRelationshipRow(
            id: UUID(),
            sourceFactId: sourceFactId,
            targetFactId: targetFactId,
            relationshipType: relationshipType,
            strength: strength
        )
        
        let response: [FactRelationshipRow] = try await client
            .from("fact_relationships")
            .insert(relationship)
            .select()
            .execute()
            .value
        
        return response.first ?? relationship
        #else
        throw NSError(domain: "FactService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Supabase is not available"])
        #endif
    }
}

// MARK: - Supabase Fact Insert

/// Struct for inserting facts into Supabase
private struct SupabaseFactInsert: Codable {
    let text: String
    let category: String
    let subcategory: String?
    let era: String?
    let region: String?
    let noveltyScore: Int?
    let difficulty: Int?
    let tags: [String]?
    let source: String?
    let isActive: Bool
    let reviewStatus: String
    
    enum CodingKeys: String, CodingKey {
        case text
        case category
        case subcategory
        case era
        case region
        case noveltyScore = "novelty_score"
        case difficulty
        case tags
        case source
        case isActive = "is_active"
        case reviewStatus = "review_status"
    }
}

// MARK: - Bulk Fact Input

public struct BulkFactInput: Codable {
    public let text: String
    public let category: String
    public let subcategory: String?
    public let era: String?
    public let region: String?
    public let noveltyScore: Int?
    public let difficulty: Int?
    public let tags: [String]?
    public let source: String?
    public let isActive: Bool
    public let reviewStatus: String
    
    public init(
        text: String,
        category: String,
        subcategory: String? = nil,
        era: String? = nil,
        region: String? = nil,
        noveltyScore: Int? = nil,
        difficulty: Int? = nil,
        tags: [String]? = nil,
        source: String? = nil,
        isActive: Bool = true,
        reviewStatus: String = "approved"
    ) {
        self.text = text
        self.category = category
        self.subcategory = subcategory
        self.era = era
        self.region = region
        self.noveltyScore = noveltyScore
        self.difficulty = difficulty
        self.tags = tags
        self.source = source
        self.isActive = isActive
        self.reviewStatus = reviewStatus
    }
}

// MARK: - FactRow DTO

/// Fact row from Supabase facts table
public struct FactRow: Codable, Identifiable {
    public let id: UUID
    public let text: String
    public let category: String?
    public let tags: [String]?
    public let source: String?
    public let createdAt: Date?
    
    // New fields for rabbit-hole content strategy
    public let subcategory: String?
    public let era: String?
    public let region: String?
    public let noveltyScore: Int?
    public let difficulty: Int?
    public let textHash: String?
    public let isActive: Bool?
    public let reviewStatus: String?
    
    // New fields for enhanced database schema
    public let rarityBase: Int?
    public let rarityCurrent: Int?
    public let addictivenessScore: Int?
    public let charCount: Int?
    public let wordCount: Int?
    public let sourceId: UUID?
    public let currentVersion: Int?
    public let updatedAt: Date?
    
    public init(
        id: UUID,
        text: String,
        category: String? = nil,
        tags: [String]? = nil,
        source: String? = nil,
        createdAt: Date? = nil,
        subcategory: String? = nil,
        era: String? = nil,
        region: String? = nil,
        noveltyScore: Int? = nil,
        difficulty: Int? = nil,
        textHash: String? = nil,
        isActive: Bool? = nil,
        reviewStatus: String? = nil,
        rarityBase: Int? = nil,
        rarityCurrent: Int? = nil,
        addictivenessScore: Int? = nil,
        charCount: Int? = nil,
        wordCount: Int? = nil,
        sourceId: UUID? = nil,
        currentVersion: Int? = nil,
        updatedAt: Date? = nil
    ) {
        self.id = id
        self.text = text
        self.category = category
        self.tags = tags
        self.source = source
        self.createdAt = createdAt
        self.subcategory = subcategory
        self.era = era
        self.region = region
        self.noveltyScore = noveltyScore
        self.difficulty = difficulty
        self.textHash = textHash
        self.isActive = isActive
        self.reviewStatus = reviewStatus
        self.rarityBase = rarityBase
        self.rarityCurrent = rarityCurrent
        self.addictivenessScore = addictivenessScore
        self.charCount = charCount
        self.wordCount = wordCount
        self.sourceId = sourceId
        self.currentVersion = currentVersion
        self.updatedAt = updatedAt
    }
    
    public enum CodingKeys: String, CodingKey {
        case id
        case text
        case category
        case tags
        case source
        case createdAt = "created_at"
        case subcategory
        case era
        case region
        case noveltyScore = "novelty_score"
        case difficulty
        case textHash = "text_hash"
        case isActive = "is_active"
        case reviewStatus = "review_status"
        case rarityBase = "rarity_base"
        case rarityCurrent = "rarity_current"
        case addictivenessScore = "addictiveness_score"
        case charCount = "char_count"
        case wordCount = "word_count"
        case sourceId = "source_id"
        case currentVersion = "current_version"
        case updatedAt = "updated_at"
    }
}

