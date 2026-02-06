import Foundation
import SwiftUI

/// Extended topic model with thumbnail assets for visual display
public struct TopicCategory: Identifiable, Hashable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let thumbnailAsset: String
    public let isPremium: Bool
    
    public init(id: String, title: String, subtitle: String, thumbnailAsset: String, isPremium: Bool) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.thumbnailAsset = thumbnailAsset
        self.isPremium = isPremium
    }
}

/// Catalog of visual topic categories with thumbnail assets
public enum TopicCategoryCatalog {
    public static let all: [TopicCategory] = [
        // Science & Discovery
        TopicCategory(
            id: "science",
            title: "Science",
            subtitle: "Experiments, discoveries, and breakthroughs",
            thumbnailAsset: "topic_science_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "space",
            title: "Space",
            subtitle: "Planets, stars, galaxies, and the cosmos",
            thumbnailAsset: "topic_space_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "technology",
            title: "Technology",
            subtitle: "Gadgets, software, and innovation",
            thumbnailAsset: "topic_technology_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "human-body",
            title: "Human Body",
            subtitle: "Anatomy, physiology, and amazing facts",
            thumbnailAsset: "topic_human_body_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "psychology",
            title: "Psychology",
            subtitle: "Behavior, cognition, and the mind",
            thumbnailAsset: "topic_psychology_thumb",
            isPremium: false
        ),
        
        // Nature & Animals
        TopicCategory(
            id: "animals",
            title: "Animals",
            subtitle: "Wildlife, pets, and creatures",
            thumbnailAsset: "topic_animals_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "ocean",
            title: "Ocean",
            subtitle: "Marine life and underwater wonders",
            thumbnailAsset: "topic_ocean_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "nature",
            title: "Nature",
            subtitle: "Plants, ecosystems, and natural world",
            thumbnailAsset: "topic_nature_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "weather",
            title: "Weather",
            subtitle: "Climate, storms, and atmospheric phenomena",
            thumbnailAsset: "topic_weather_thumb",
            isPremium: false
        ),
        
        // History & Culture
        TopicCategory(
            id: "history",
            title: "History",
            subtitle: "Events, people, and timelines",
            thumbnailAsset: "topic_history_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "ancient-civilizations",
            title: "Ancient Civilizations",
            subtitle: "Egypt, Rome, Greece, and more",
            thumbnailAsset: "topic_ancient_civilizations_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "geography",
            title: "Geography",
            subtitle: "Countries, landmarks, and places",
            thumbnailAsset: "topic_geography_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "countries-cultures",
            title: "Countries & Cultures",
            subtitle: "People, traditions, and customs",
            thumbnailAsset: "topic_countries_cultures_thumb",
            isPremium: false
        ),
        
        // Money & Business
        TopicCategory(
            id: "money",
            title: "Money",
            subtitle: "Finance, currency, and wealth",
            thumbnailAsset: "topic_money_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "business",
            title: "Business",
            subtitle: "Companies, entrepreneurship, and markets",
            thumbnailAsset: "topic_business_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "economics",
            title: "Economics",
            subtitle: "Markets, trade, and economic systems",
            thumbnailAsset: "topic_economics_thumb",
            isPremium: false
        ),
        
        // Transportation
        TopicCategory(
            id: "cars",
            title: "Cars",
            subtitle: "Automobiles, racing, and vehicles",
            thumbnailAsset: "topic_cars_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "aviation",
            title: "Aviation",
            subtitle: "Aircraft, flight, and aerospace",
            thumbnailAsset: "topic_aviation_thumb",
            isPremium: false
        ),
        
        // Entertainment
        TopicCategory(
            id: "sports",
            title: "Sports",
            subtitle: "Athletes, games, and competitions",
            thumbnailAsset: "topic_sports_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "food",
            title: "Food",
            subtitle: "Cuisine, recipes, and culinary facts",
            thumbnailAsset: "topic_food_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "art-design",
            title: "Art & Design",
            subtitle: "Creativity, artists, and visual arts",
            thumbnailAsset: "topic_art_design_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "music",
            title: "Music",
            subtitle: "Songs, artists, and musical facts",
            thumbnailAsset: "topic_music_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "movies",
            title: "Movies",
            subtitle: "Films, pop culture, and entertainment",
            thumbnailAsset: "topic_movies_thumb",
            isPremium: false
        ),
        
        // Philosophy & Belief
        TopicCategory(
            id: "religion-belief",
            title: "Religion & Belief",
            subtitle: "Faith, practice, and spirituality",
            thumbnailAsset: "topic_religion_belief_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "philosophy",
            title: "Philosophy",
            subtitle: "Ideas, inquiry, and wisdom",
            thumbnailAsset: "topic_philosophy_thumb",
            isPremium: false
        ),
        
        // Fun & Miscellaneous
        TopicCategory(
            id: "weird-facts",
            title: "Weird Facts",
            subtitle: "Strange, surprising, and unusual",
            thumbnailAsset: "topic_weird_facts_thumb",
            isPremium: false
        ),
        TopicCategory(
            id: "did-you-know",
            title: "Did You Know?",
            subtitle: "General mix of interesting facts",
            thumbnailAsset: "topic_did_you_know_thumb",
            isPremium: false
        ),
        
        // Additional topics
        TopicCategory(
            id: "dinosaurs",
            title: "Dinosaurs",
            subtitle: "Prehistoric creatures and fossils",
            thumbnailAsset: "topic_dinosaurs_thumb",
            isPremium: false
        )
    ]
    
    // MARK: - Convenience Accessors
    public static var free: [TopicCategory] {
        all.filter { !$0.isPremium }
    }
    
    public static var premium: [TopicCategory] {
        all.filter { $0.isPremium }
    }
    
    public static func category(withID id: String) -> TopicCategory? {
        all.first { $0.id == id }
    }
    
    public static func filtered(by searchText: String) -> [TopicCategory] {
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return all
        }
        let query = searchText.lowercased()
        return all.filter { category in
            category.title.lowercased().contains(query) ||
            category.subtitle.lowercased().contains(query)
        }
    }
}

