import Foundation
import SwiftUI

// MARK: - Topics
enum Topic: String, CaseIterable, Identifiable, Hashable {
    case motivation, faith, science, funFacts, productivity, money, health
    var id: String { rawValue }

    var title: String {
        switch self {
        case .motivation: return "Motivation"
        case .faith: return "Faith"
        case .science: return "Science"
        case .funFacts: return "Fun Facts"
        case .productivity: return "Productivity"
        case .money: return "Money/Business"
        case .health: return "Health"
        }
    }

    var systemImage: String {
        switch self {
        case .motivation: return "bolt.fill"
        case .faith: return "cross"
        case .science: return "atom"
        case .funFacts: return "sparkles"
        case .productivity: return "checkmark.circle.fill"
        case .money: return "dollarsign.circle.fill"
        case .health: return "heart.fill"
        }
    }
}

// MARK: - Feed Item
struct FeedItem: Identifiable, Hashable {
    let id: String
    let text: String
    let topic: Topic
    let source: String?
    let topicID: String? // Original topicID from fact category mapping
    let category: String? // Category name from fact for icon lookup
}

// MARK: - Themes
struct ThemeWallpaper: Identifiable, Hashable {
    let id: String
    let name: String
    let assetName: String
    let isPremium: Bool
}

// MARK: - Sample Data
enum FeedSamples {
    static let all: [FeedItem] = [
        .init(id: UUID().uuidString, text: "The only limit to our realization of tomorrow is our doubts of today.", topic: .motivation, source: nil, topicID: nil, category: nil),
        .init(id: UUID().uuidString, text: "You miss 100% of the shots you don't take.", topic: .motivation, source: nil, topicID: nil, category: nil),
        .init(id: UUID().uuidString, text: "Bananas are berries, but strawberries aren't.", topic: .science, source: nil, topicID: nil, category: nil),
        .init(id: UUID().uuidString, text: "Octopuses have three hearts and blue blood.", topic: .science, source: nil, topicID: nil, category: nil),
        .init(id: UUID().uuidString, text: "A group of flamingos is called a flamboyance.", topic: .funFacts, source: nil, topicID: nil, category: nil),
        .init(id: UUID().uuidString, text: "Sharks existed before trees.", topic: .funFacts, source: nil, topicID: nil, category: nil),
        .init(id: UUID().uuidString, text: "The first oranges weren't orange—they were green.", topic: .funFacts, source: nil, topicID: nil, category: nil),
        .init(id: UUID().uuidString, text: "Success is not final, failure is not fatal: It is the courage to continue that counts.", topic: .motivation, source: nil, topicID: nil, category: nil),
        .init(id: UUID().uuidString, text: "There are more stars in the universe than grains of sand on Earth.", topic: .science, source: nil, topicID: nil, category: nil),
        .init(id: UUID().uuidString, text: "Reading for six minutes a day can reduce stress by up to 68%.", topic: .health, source: nil, topicID: nil, category: nil),
        .init(id: UUID().uuidString, text: "Self-discipline is the bridge between goals and accomplishment.", topic: .productivity, source: nil, topicID: nil, category: nil),
        .init(id: UUID().uuidString, text: "An investment in knowledge pays the best interest.", topic: .money, source: nil, topicID: nil, category: nil)
    ]
}

enum ThemeCatalog {
    static let all: [ThemeWallpaper] = [
        .init(id: "default", name: "Default", assetName: "wallpaper_default", isPremium: false),
        .init(id: "sunset", name: "Sunset", assetName: "wallpaper_sunset", isPremium: false),
        .init(id: "ocean", name: "Ocean", assetName: "wallpaper_ocean", isPremium: false),
        .init(id: "forest", name: "Forest", assetName: "wallpaper_forest", isPremium: false)
    ]
}
