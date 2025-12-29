import Foundation
import SwiftUI

struct Subtopic: Identifiable, Hashable {
    let id: String
    let title: String
}

struct ExploreTopic: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String // SF Symbol name
    let isPopular: Bool
    let isFree: Bool
    let forYouRank: Int?
    let subtopics: [Subtopic]
}

struct FactItem: Identifiable, Hashable {
    let id: String
    let topicID: String
    let subtopicID: String?
    let text: String
    let source: String?
    let isUserCreated: Bool
    let createdAt: Date
}

enum ExploreCatalog {
    static let all: [ExploreTopic] = [
        ExploreTopic(id: "science", title: "Science", subtitle: "Experiments, discoveries, breakthroughs", icon: "atom", isPopular: true, isFree: true, forYouRank: 1, subtopics: [
            .init(id: "chemistry", title: "Chemistry"),
            .init(id: "physics", title: "Physics"),
            .init(id: "biology", title: "Biology")
        ]),
        ExploreTopic(id: "space", title: "Space", subtitle: "Planets, stars, and galaxies", icon: "moon.stars", isPopular: true, isFree: true, forYouRank: 2, subtopics: []),
        ExploreTopic(id: "technology", title: "Technology", subtitle: "Gadgets, software, and innovation", icon: "gearshape.2", isPopular: true, isFree: true, forYouRank: 3, subtopics: []),
        ExploreTopic(id: "engineering", title: "Engineering", subtitle: "Design and build the world", icon: "wrench.and.screwdriver", isPopular: false, isFree: true, forYouRank: 10, subtopics: []),
        ExploreTopic(id: "medicine", title: "Medicine & Health", subtitle: "Care, cures, and wellness", icon: "cross.case.fill", isPopular: true, isFree: true, forYouRank: 4, subtopics: []),
        ExploreTopic(id: "psychology", title: "Psychology & The Mind", subtitle: "Behavior and cognition", icon: "brain.head.profile", isPopular: true, isFree: true, forYouRank: 5, subtopics: []),
        ExploreTopic(id: "human-body", title: "Human Body", subtitle: "Anatomy and function", icon: "figure.walk", isPopular: false, isFree: true, forYouRank: 11, subtopics: []),
        ExploreTopic(id: "animals", title: "Animals", subtitle: "Creatures great and small", icon: "pawprint.fill", isPopular: true, isFree: true, forYouRank: 6, subtopics: [
            .init(id: "big-cats", title: "Big Cats"),
            .init(id: "dogs", title: "Dogs"),
            .init(id: "birds", title: "Birds"),
            .init(id: "insects", title: "Insects"),
            .init(id: "deep-sea", title: "Deep Sea")
        ]),
        ExploreTopic(id: "ocean", title: "Ocean & Sea Life", subtitle: "Underwater wonders", icon: "tortoise.fill", isPopular: false, isFree: true, forYouRank: 12, subtopics: []),
        ExploreTopic(id: "dinosaurs", title: "Dinosaurs", subtitle: "Ancient giants", icon: "t.rex", isPopular: false, isFree: true, forYouRank: 20, subtopics: []),
        ExploreTopic(id: "nature", title: "Nature", subtitle: "Living world around us", icon: "leaf.fill", isPopular: true, isFree: true, forYouRank: 7, subtopics: []),
        ExploreTopic(id: "weather", title: "Weather & Earth", subtitle: "Storms, quakes, and climate", icon: "cloud.sun.rain", isPopular: true, isFree: true, forYouRank: 8, subtopics: []),
        ExploreTopic(id: "history", title: "History", subtitle: "Events that shaped us", icon: "book.closed", isPopular: true, isFree: true, forYouRank: 9, subtopics: []),
        ExploreTopic(id: "ancient", title: "Ancient Civilizations", subtitle: "Egypt, Rome, and beyond", icon: "building.columns", isPopular: false, isFree: true, forYouRank: 13, subtopics: []),
        ExploreTopic(id: "war", title: "War & Strategy", subtitle: "Tactics and conflicts", icon: "shield", isPopular: false, isFree: true, forYouRank: 14, subtopics: []),
        ExploreTopic(id: "geography", title: "Geography", subtitle: "Maps and places", icon: "globe", isPopular: false, isFree: true, forYouRank: 15, subtopics: []),
        ExploreTopic(id: "cultures", title: "Countries & Cultures", subtitle: "People and traditions", icon: "globe", isPopular: true, isFree: true, forYouRank: 16, subtopics: []),
        ExploreTopic(id: "money", title: "Money & Personal Finance", subtitle: "Saving and investing", icon: "dollarsign.circle.fill", isPopular: true, isFree: true, forYouRank: 17, subtopics: [
            .init(id: "saving", title: "Saving"),
            .init(id: "investing", title: "Investing"),
            .init(id: "credit", title: "Credit"),
            .init(id: "taxes", title: "Taxes")
        ]),
        ExploreTopic(id: "business", title: "Business & Entrepreneurship", subtitle: "Build and grow", icon: "briefcase.fill", isPopular: true, isFree: true, forYouRank: 18, subtopics: []),
        ExploreTopic(id: "economics", title: "Economics", subtitle: "Markets and policy", icon: "chart.line.uptrend.xyaxis", isPopular: false, isFree: true, forYouRank: 19, subtopics: []),
        ExploreTopic(id: "cars", title: "Cars & Engines", subtitle: "Machines and power", icon: "car.fill", isPopular: true, isFree: true, forYouRank: 21, subtopics: [
            .init(id: "supercars", title: "Supercars"),
            .init(id: "evs", title: "EVs"),
            .init(id: "jdm", title: "JDM"),
            .init(id: "engines", title: "Engines")
        ]),
        ExploreTopic(id: "aviation", title: "Aviation", subtitle: "Flight and aircraft", icon: "airplane", isPopular: false, isFree: true, forYouRank: 22, subtopics: []),
        ExploreTopic(id: "sports", title: "Sports Facts", subtitle: "Records and trivia", icon: "sportscourt", isPopular: true, isFree: true, forYouRank: 23, subtopics: []),
        ExploreTopic(id: "food", title: "Food & Nutrition", subtitle: "Eat and thrive", icon: "fork.knife", isPopular: true, isFree: true, forYouRank: 24, subtopics: []),
        ExploreTopic(id: "art", title: "Art & Design", subtitle: "Creativity and craft", icon: "paintpalette.fill", isPopular: false, isFree: true, forYouRank: 25, subtopics: []),
        ExploreTopic(id: "music", title: "Music Facts", subtitle: "Songs and sounds", icon: "music.note", isPopular: false, isFree: true, forYouRank: 26, subtopics: []),
        ExploreTopic(id: "movies", title: "Movies & Pop Culture", subtitle: "Films and media", icon: "film.fill", isPopular: true, isFree: true, forYouRank: 27, subtopics: []),
        ExploreTopic(id: "religion", title: "Religion & Belief", subtitle: "Faith and practice", icon: "book", isPopular: false, isFree: true, forYouRank: 28, subtopics: []),
        ExploreTopic(id: "philosophy", title: "Philosophy", subtitle: "Ideas and inquiry", icon: "lightbulb", isPopular: false, isFree: true, forYouRank: 29, subtopics: []),
        ExploreTopic(id: "weird", title: "Weird Facts", subtitle: "Strange and surprising", icon: "sparkles", isPopular: true, isFree: true, forYouRank: 30, subtopics: []),
        ExploreTopic(id: "didyouknow", title: "Did You Know?", subtitle: "General mix", icon: "questionmark.circle", isPopular: true, isFree: true, forYouRank: 31, subtopics: [])
    ]

    static var forYou: [ExploreTopic] { all.sorted { ($0.forYouRank ?? Int.max) < ($1.forYouRank ?? Int.max) }.prefix(10).map { $0 } }
    static var popular: [ExploreTopic] { all.filter { $0.isPopular } }
    static var free: [ExploreTopic] { all.filter { $0.isFree } }
}
