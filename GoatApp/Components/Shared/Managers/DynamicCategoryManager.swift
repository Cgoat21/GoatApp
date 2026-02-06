//
//  DynamicCategoryManager.swift
//  GoatApp
//
//  Manages dynamic categories fetched from Supabase
//

import Foundation
import Combine

/// Represents a dynamic category from Supabase
public struct DynamicCategory: Identifiable, Hashable, Codable {
    public let id: String
    public let name: String
    public let factCount: Int
    public let topicID: String
    public let iconName: String
    public let isPremium: Bool
    public let isFeatured: Bool
    
    public init(id: String, name: String, factCount: Int, topicID: String, iconName: String, isPremium: Bool = false, isFeatured: Bool = false) {
        self.id = id
        self.name = name
        self.factCount = factCount
        self.topicID = topicID
        self.iconName = iconName
        self.isPremium = isPremium
        self.isFeatured = isFeatured
    }
    
    // Custom decoder to handle backward compatibility with cached data
    enum CodingKeys: String, CodingKey {
        case id, name, factCount, topicID, iconName, isPremium, isFeatured
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        factCount = try container.decode(Int.self, forKey: .factCount)
        topicID = try container.decode(String.self, forKey: .topicID)
        // Handle backward compatibility: if iconName doesn't exist, use default
        iconName = try container.decodeIfPresent(String.self, forKey: .iconName) ?? "book.fill"
        // Handle backward compatibility: if fields don't exist, use defaults
        isPremium = try container.decodeIfPresent(Bool.self, forKey: .isPremium) ?? false
        isFeatured = try container.decodeIfPresent(Bool.self, forKey: .isFeatured) ?? false
    }
}

/// Manager for dynamic categories from Supabase
@MainActor
public final class DynamicCategoryManager: ObservableObject {
    public static let shared = DynamicCategoryManager()
    
    @Published public var categories: [DynamicCategory] = []
    @Published public var isLoading: Bool = false
    @Published public var lastLoadTime: Date?
    
    private var categoryCounts: [String: Int] = [:]
    private var categoryMetadata: [String: CategoryMetadataRow] = [:] // Cache metadata by category name
    private let cacheKey = "cached_categories_v3" // Updated to v3 to invalidate old cache without iconName
    private let cacheExpirationTime: TimeInterval = 300 // 5 minutes
    private let minimumFactCount = 5 // Minimum fact count threshold
    
    private init() {
        loadCachedCategories()
    }
    
    /// Loads categories from Supabase with metadata
    public func loadCategories() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            print("📡 DynamicCategoryManager: Fetching categories from Supabase...")
            
            // Fetch categories, counts, and metadata in parallel
            // Make counts and metadata non-blocking - if they fail, we still load categories
            async let categoryNamesTask = FactService.shared.fetchAllCategories()
            async let countsTask: [String: Int] = {
                do {
                    return try await FactService.shared.fetchCategoryCounts()
                } catch {
                    print("⚠️ DynamicCategoryManager: Failed to fetch counts, using empty dictionary: \(error)")
                    return [:]
                }
            }()
            async let metadataTask: [CategoryMetadataRow] = {
                do {
                    return try await FactService.shared.fetchCategoryMetadata()
                } catch {
                    print("⚠️ DynamicCategoryManager: Failed to fetch metadata, using empty array: \(error)")
                    return []
                }
            }()
            
            let categoryNames = try await categoryNamesTask
            let counts = await countsTask
            let metadata = await metadataTask
            
            print("📡 DynamicCategoryManager: Fetched \(categoryNames.count) category names: \(categoryNames.joined(separator: ", "))")
            print("📡 DynamicCategoryManager: Fetched counts for \(counts.count) categories")
            print("📡 DynamicCategoryManager: Fetched metadata for \(metadata.count) categories")
            
            categoryCounts = counts
            
            // Build metadata lookup dictionary
            categoryMetadata = Dictionary(uniqueKeysWithValues: metadata.map { ($0.categoryName, $0) })
            
            var categoriesWithMetadata = 0
            var categoriesWithoutMetadata = 0
            
            // Convert to DynamicCategory using metadata, with fallback for missing metadata
            categories = categoryNames.compactMap { name in
                let factCount = counts[name] ?? 0
                
                // Get metadata for this category
                if let metadata = categoryMetadata[name] {
                    categoriesWithMetadata += 1
                    return DynamicCategory(
                        id: metadata.topicID,
                        name: name,
                        factCount: factCount,
                        topicID: metadata.topicID,
                        iconName: metadata.iconName,
                        isPremium: metadata.isPremium,
                        isFeatured: metadata.isFeatured
                    )
                } else {
                    // Fallback: Create default metadata for categories without entries
                    categoriesWithoutMetadata += 1
                    print("⚠️ DynamicCategoryManager: No metadata found for category '\(name)', creating default entry")
                    
                    let defaultTopicID = generateTopicID(from: name)
                    let defaultIcon = getDefaultIcon(for: name)
                    
                    return DynamicCategory(
                        id: defaultTopicID,
                        name: name,
                        factCount: factCount,
                        topicID: defaultTopicID,
                        iconName: defaultIcon,
                        isPremium: false,
                        isFeatured: false
                    )
                }
            }
            .sorted { $0.name < $1.name }
            
            lastLoadTime = Date()
            saveCachedCategories()
            
            print("✅ DynamicCategoryManager: Loaded \(categories.count) dynamic categories from Supabase")
            print("   📊 Statistics:")
            print("      - Categories with metadata: \(categoriesWithMetadata)")
            print("      - Categories with default metadata: \(categoriesWithoutMetadata)")
            print("      - Total categories: \(categories.count)")
            print("   📋 Categories: \(categories.map { "\($0.name) (\($0.factCount) facts, icon: \($0.iconName))" }.joined(separator: ", "))")
        } catch {
            print("❌ DynamicCategoryManager: Failed to load categories from Supabase: \(error.localizedDescription)")
            print("   Error details: \(error)")
            // If cache exists and not expired, use it
            if categories.isEmpty {
                print("📦 DynamicCategoryManager: Attempting to load from cache...")
                loadCachedCategories()
                print("📦 DynamicCategoryManager: Loaded \(categories.count) categories from cache")
            }
        }
    }
    
    /// Generates a topic ID (slug) from category name
    private func generateTopicID(from categoryName: String) -> String {
        return categoryName.lowercased()
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "[^a-z0-9-]", with: "", options: .regularExpression)
    }
    
    /// Gets default icon for a category name
    private func getDefaultIcon(for categoryName: String) -> String {
        let normalized = categoryName.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Comprehensive icon mapping
        switch normalized {
        case "animals", "animal": return "pawprint.fill"
        case "science", "physics", "chemistry": return "atom"
        case "space", "astronomy": return "moon.stars.fill"
        case "technology", "tech", "engineering": return "laptopcomputer"
        case "human body", "humanbody", "body", "medicine", "health": return "figure.stand"
        case "psychology", "mind", "neuroscience": return "brain.head.profile"
        case "ocean", "sea", "oceanography": return "water.waves"
        case "dinosaurs", "dinosaur", "paleontology": return "figure.walk"
        case "nature", "ecology", "biology": return "leaf.fill"
        case "geology", "meteorology", "weather": return "cloud.fill"
        case "history": return "book.closed.fill"
        case "ancient civilizations", "ancient", "archaeology": return "building.columns.fill"
        case "geography": return "globe"
        case "countries", "cultures", "culture": return "map.fill"
        case "money", "finance": return "dollarsign.circle.fill"
        case "business", "entrepreneurship": return "briefcase.fill"
        case "economics": return "chart.line.uptrend.xyaxis"
        case "cars", "car", "automotive": return "car.fill"
        case "aviation", "aerospace": return "airplane"
        case "art", "design": return "paintbrush.fill"
        case "music": return "music.note"
        case "movies", "film", "cinema": return "tv.fill"
        case "theater", "dance", "performance": return "theatermasks.fill"
        case "photography": return "camera.fill"
        case "gaming", "games": return "gamecontroller.fill"
        case "literature", "books", "reading": return "book.fill"
        case "sports", "athletics": return "sportscourt.fill"
        case "food", "cooking", "culinary": return "fork.knife"
        case "fashion", "style": return "tshirt.fill"
        case "philosophy": return "lightbulb.fill"
        case "religion", "belief", "faith", "spirituality": return "book.closed.fill"
        case "mythology": return "sparkles"
        case "politics", "government": return "building.2.fill"
        case "law", "legal": return "scale.3d"
        case "language", "linguistics": return "text.bubble.fill"
        case "weird", "weird facts", "strange": return "sparkles"
        case "did you know", "didyouknow", "general", "trivia", "fun facts": return "questionmark.circle.fill"
        case "architecture": return "building.columns.fill"
        case "invention", "innovation": return "lightbulb.fill"
        case "math", "mathematics": return "function"
        case "anthropology", "sociology": return "person.3.fill"
        default: return "book.fill"
        }
    }
    
    /// Gets category by name
    public func category(named name: String) -> DynamicCategory? {
        return categories.first { $0.name.lowercased() == name.lowercased() }
    }
    
    /// Gets fact count for a category
    public func factCount(for category: String) -> Int {
        return categoryCounts[category] ?? 0
    }
    
    /// Gets premium categories (filtered by minimum fact count, limited to top 10)
    public func getPremiumCategories(limit: Int = 10) -> [DynamicCategory] {
        return categories
            .filter { $0.isPremium && $0.factCount >= minimumFactCount }
            .sorted { $0.factCount > $1.factCount }
            .prefix(limit)
            .map { $0 }
    }
    
    /// Gets featured free categories (featured but not premium, filtered by minimum fact count, limited to top 10)
    public func getFeaturedCategories(limit: Int = 10) -> [DynamicCategory] {
        return categories
            .filter { $0.isFeatured && !$0.isPremium && $0.factCount >= minimumFactCount }
            .sorted { $0.factCount > $1.factCount }
            .prefix(limit)
            .map { $0 }
    }
    
    /// Gets trending categories from Supabase
    /// Returns fallback (top categories by fact count) if trending function doesn't exist or returns empty
    public func getTrendingCategories(limit: Int = 10) async throws -> [DynamicCategory] {
        do {
            let metadata = try await FactService.shared.fetchTrendingCategories(limit: limit)
            
            // If metadata is empty, use fallback: top categories by fact count
            guard !metadata.isEmpty else {
                print("⚠️ DynamicCategoryManager.getTrendingCategories: No trending data available, using fallback")
                return getTrendingFallback(limit: limit)
            }
            
            // Convert metadata to DynamicCategory
            let trending = metadata.compactMap { meta in
                // Find the category in our loaded categories to get fact count
                if let existingCategory = categories.first(where: { $0.name == meta.categoryName }) {
                    return existingCategory
                }
                
                // If not found, create a new one (fact count will be 0, but that's okay for trending)
                return DynamicCategory(
                    id: meta.topicID,
                    name: meta.categoryName,
                    factCount: categoryCounts[meta.categoryName] ?? 0,
                    topicID: meta.topicID,
                    iconName: meta.iconName,
                    isPremium: meta.isPremium,
                    isFeatured: meta.isFeatured
                )
            }
            
            // If we got some trending but not enough, fill with fallback
            if trending.count < limit {
                let fallback = getTrendingFallback(limit: limit - trending.count)
                let trendingNames = Set(trending.map { $0.name })
                let additional = fallback.filter { !trendingNames.contains($0.name) }
                return trending + additional
            }
            
            return trending
        } catch {
            print("⚠️ DynamicCategoryManager.getTrendingCategories: Failed to fetch trending categories: \(error), using fallback")
            // Return fallback instead of empty array
            return getTrendingFallback(limit: limit)
        }
    }
    
    /// Fallback: Get top categories by fact count when trending data is unavailable
    private func getTrendingFallback(limit: Int) -> [DynamicCategory] {
        // Use a lower threshold for trending fallback to ensure we always have content
        // This ensures trending section is never empty
        return Array(categories
            .filter { $0.factCount >= 1 } // Lower threshold for trending (vs minimumFactCount for other sections)
            .sorted { $0.factCount > $1.factCount }
            .prefix(limit))
    }
    
    /// Gets personalized "For You" categories based on user interests (filtered by minimum fact count, limited to top 10)
    /// Sorted by user preferences: matching interests first (by fact count), then non-matching (by fact count)
    public func getForYouCategories(interests: [String], limit: Int = 10) -> [DynamicCategory] {
        // Filter by minimum fact count first
        let eligibleCategories = categories.filter { $0.factCount >= minimumFactCount }
        
        // If no interests, return most popular categories
        guard !interests.isEmpty else {
            return Array(eligibleCategories.sorted { $0.factCount > $1.factCount }.prefix(limit))
        }
        
        // Map interest topic IDs to category names
        let interestTopicIDs = Set(interests)
        
        // Separate matching and non-matching categories
        let matchingCategories = eligibleCategories.filter { category in
            interestTopicIDs.contains(category.topicID)
        }
        let nonMatchingCategories = eligibleCategories.filter { category in
            !interestTopicIDs.contains(category.topicID)
        }
        
        // Sort matching categories by fact count (descending)
        let sortedMatching = matchingCategories.sorted { $0.factCount > $1.factCount }
        
        // Sort non-matching categories by fact count (descending)
        let sortedNonMatching = nonMatchingCategories.sorted { $0.factCount > $1.factCount }
        
        // Combine: matching first, then non-matching
        let combined = sortedMatching + sortedNonMatching
        
        return Array(combined.prefix(limit))
    }
    
    /// Gets topic ID for a category name from metadata
    public func getTopicID(for categoryName: String) -> String? {
        return categoryMetadata[categoryName]?.topicID ?? categories.first(where: { $0.name == categoryName })?.topicID
    }
    
    /// Gets icon name for a category from metadata
    public func getIconName(for categoryName: String) -> String {
        return categoryMetadata[categoryName]?.iconName ?? categories.first(where: { $0.name == categoryName })?.iconName ?? "book.fill"
    }
    
    /// Saves categories to cache
    private func saveCachedCategories() {
        guard let encoded = try? JSONEncoder().encode(categories) else { return }
        UserDefaults.standard.set(encoded, forKey: cacheKey)
        UserDefaults.standard.set(lastLoadTime, forKey: "\(cacheKey)_time")
    }
    
    /// Loads categories from cache
    private func loadCachedCategories() {
        guard let data = UserDefaults.standard.data(forKey: cacheKey),
              let cached = try? JSONDecoder().decode([DynamicCategory].self, from: data),
              let loadTime = UserDefaults.standard.object(forKey: "\(cacheKey)_time") as? Date else {
            return
        }
        
        // Check if cache is still valid
        if Date().timeIntervalSince(loadTime) < cacheExpirationTime {
            categories = cached
            lastLoadTime = loadTime
            print("✅ Loaded \(categories.count) categories from cache")
        }
    }
}
