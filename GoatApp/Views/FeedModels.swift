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
    let author: String?
    let source: String?
    let topicID: String? // DEBUG: Original topicID from fact category mapping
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
        .init(id: UUID().uuidString, text: "The only limit to our realization of tomorrow is our doubts of today.", topic: .motivation, author: "Franklin D. Roosevelt", source: nil, topicID: nil),
        .init(id: UUID().uuidString, text: "You miss 100% of the shots you don't take.", topic: .motivation, author: "Wayne Gretzky", source: nil, topicID: nil),
        .init(id: UUID().uuidString, text: "Bananas are berries, but strawberries aren't.", topic: .science, author: nil, source: nil, topicID: nil),
        .init(id: UUID().uuidString, text: "Octopuses have three hearts and blue blood.", topic: .science, author: nil, source: nil, topicID: nil),
        .init(id: UUID().uuidString, text: "A group of flamingos is called a flamboyance.", topic: .funFacts, author: nil, source: nil, topicID: nil),
        .init(id: UUID().uuidString, text: "Sharks existed before trees.", topic: .funFacts, author: nil, source: nil, topicID: nil),
        .init(id: UUID().uuidString, text: "The first oranges weren't orange—they were green.", topic: .funFacts, author: nil, source: nil, topicID: nil),
        .init(id: UUID().uuidString, text: "Success is not final, failure is not fatal: It is the courage to continue that counts.", topic: .motivation, author: "Winston Churchill", source: nil, topicID: nil),
        .init(id: UUID().uuidString, text: "There are more stars in the universe than grains of sand on Earth.", topic: .science, author: nil, source: nil, topicID: nil),
        .init(id: UUID().uuidString, text: "Reading for six minutes a day can reduce stress by up to 68%.", topic: .health, author: nil, source: nil, topicID: nil),
        .init(id: UUID().uuidString, text: "Self-discipline is the bridge between goals and accomplishment.", topic: .productivity, author: "Jim Rohn", source: nil, topicID: nil),
        .init(id: UUID().uuidString, text: "An investment in knowledge pays the best interest.", topic: .money, author: "Benjamin Franklin", source: nil, topicID: nil)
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
