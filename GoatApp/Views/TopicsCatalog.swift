import Foundation
import SwiftUI

// MARK: - TopicsCatalog
enum TopicsCatalog {
    // MARK: - Nested Types
    struct Subtopic: Identifiable, Hashable {
        let id: String
        let title: String
    }
    
    struct Topic: Identifiable, Hashable {
        let id: String
        let title: String
        let subtitle: String
        let icon: String // SF Symbol name
        let isPopular: Bool
        let isFree: Bool
        let forYouRank: Int?
        let subtopics: [Subtopic]
    }
    
    // MARK: - Catalog Data
    static let all: [Topic] = [
        // Science & Discovery
        Topic(
            id: "science",
            title: "Science",
            subtitle: "Experiments, discoveries, and breakthroughs",
            icon: "atom",
            isPopular: true,
            isFree: true,
            forYouRank: 1,
            subtopics: [
                Subtopic(id: "chemistry", title: "Chemistry"),
                Subtopic(id: "physics", title: "Physics"),
                Subtopic(id: "biology", title: "Biology"),
                Subtopic(id: "astronomy", title: "Astronomy")
            ]
        ),
        Topic(
            id: "space",
            title: "Space",
            subtitle: "Planets, stars, galaxies, and the cosmos",
            icon: "moon.stars.fill",
            isPopular: true,
            isFree: true,
            forYouRank: 2,
            subtopics: [
                Subtopic(id: "planets", title: "Planets"),
                Subtopic(id: "stars", title: "Stars"),
                Subtopic(id: "black-holes", title: "Black Holes"),
                Subtopic(id: "space-exploration", title: "Space Exploration")
            ]
        ),
        Topic(
            id: "technology",
            title: "Technology",
            subtitle: "Gadgets, software, and innovation",
            icon: "gearshape.2.fill",
            isPopular: true,
            isFree: true,
            forYouRank: 3,
            subtopics: [
                Subtopic(id: "ai", title: "Artificial Intelligence"),
                Subtopic(id: "computers", title: "Computers"),
                Subtopic(id: "internet", title: "Internet"),
                Subtopic(id: "robotics", title: "Robotics")
            ]
        ),
        Topic(
            id: "human-body",
            title: "Human Body",
            subtitle: "Anatomy, physiology, and amazing facts",
            icon: "figure.walk",
            isPopular: true,
            isFree: true,
            forYouRank: 4,
            subtopics: [
                Subtopic(id: "organs", title: "Organs"),
                Subtopic(id: "brain", title: "Brain"),
                Subtopic(id: "senses", title: "Senses"),
                Subtopic(id: "cells", title: "Cells")
            ]
        ),
        Topic(
            id: "psychology",
            title: "Psychology",
            subtitle: "Behavior, cognition, and the mind",
            icon: "brain.head.profile",
            isPopular: true,
            isFree: true,
            forYouRank: 5,
            subtopics: [
                Subtopic(id: "behavior", title: "Behavior"),
                Subtopic(id: "memory", title: "Memory"),
                Subtopic(id: "emotions", title: "Emotions"),
                Subtopic(id: "personality", title: "Personality")
            ]
        ),
        
        // Animals & Nature
        Topic(
            id: "animals",
            title: "Animals",
            subtitle: "Creatures great and small",
            icon: "pawprint.fill",
            isPopular: true,
            isFree: true,
            forYouRank: 6,
            subtopics: [
                Subtopic(id: "mammals", title: "Mammals"),
                Subtopic(id: "birds", title: "Birds"),
                Subtopic(id: "reptiles", title: "Reptiles"),
                Subtopic(id: "insects", title: "Insects"),
                Subtopic(id: "marine-animals", title: "Marine Animals")
            ]
        ),
        Topic(
            id: "ocean",
            title: "Ocean",
            subtitle: "Underwater wonders and sea life",
            icon: "water.waves",
            isPopular: true,
            isFree: true,
            forYouRank: 7,
            subtopics: [
                Subtopic(id: "deep-sea", title: "Deep Sea"),
                Subtopic(id: "coral-reefs", title: "Coral Reefs"),
                Subtopic(id: "whales", title: "Whales"),
                Subtopic(id: "sharks", title: "Sharks")
            ]
        ),
        Topic(
            id: "dinosaurs",
            title: "Dinosaurs",
            subtitle: "Ancient giants and prehistoric life",
            icon: "t.rex",
            isPopular: true,
            isFree: true,
            forYouRank: 8,
            subtopics: [
                Subtopic(id: "t-rex", title: "T-Rex"),
                Subtopic(id: "herbivores", title: "Herbivores"),
                Subtopic(id: "flying-dinosaurs", title: "Flying Dinosaurs"),
                Subtopic(id: "marine-dinosaurs", title: "Marine Dinosaurs")
            ]
        ),
        Topic(
            id: "nature",
            title: "Nature",
            subtitle: "The living world around us",
            icon: "leaf.fill",
            isPopular: true,
            isFree: true,
            forYouRank: 9,
            subtopics: [
                Subtopic(id: "plants", title: "Plants"),
                Subtopic(id: "trees", title: "Trees"),
                Subtopic(id: "flowers", title: "Flowers"),
                Subtopic(id: "ecosystems", title: "Ecosystems")
            ]
        ),
        Topic(
            id: "weather",
            title: "Weather",
            subtitle: "Storms, climate, and Earth's systems",
            icon: "cloud.sun.rain.fill",
            isPopular: true,
            isFree: true,
            forYouRank: 10,
            subtopics: [
                Subtopic(id: "storms", title: "Storms"),
                Subtopic(id: "climate", title: "Climate"),
                Subtopic(id: "extreme-weather", title: "Extreme Weather"),
                Subtopic(id: "seasons", title: "Seasons")
            ]
        ),
        
        // History & Geography
        Topic(
            id: "history",
            title: "History",
            subtitle: "Events that shaped our world",
            icon: "book.closed.fill",
            isPopular: true,
            isFree: true,
            forYouRank: 11,
            subtopics: [
                Subtopic(id: "world-wars", title: "World Wars"),
                Subtopic(id: "ancient-history", title: "Ancient History"),
                Subtopic(id: "medieval", title: "Medieval"),
                Subtopic(id: "modern-history", title: "Modern History")
            ]
        ),
        Topic(
            id: "ancient-civilizations",
            title: "Ancient Civilizations",
            subtitle: "Egypt, Rome, Greece, and beyond",
            icon: "building.columns.fill",
            isPopular: true,
            isFree: true,
            forYouRank: 12,
            subtopics: [
                Subtopic(id: "egypt", title: "Ancient Egypt"),
                Subtopic(id: "rome", title: "Ancient Rome"),
                Subtopic(id: "greece", title: "Ancient Greece"),
                Subtopic(id: "mesopotamia", title: "Mesopotamia")
            ]
        ),
        Topic(
            id: "geography",
            title: "Geography",
            subtitle: "Maps, places, and Earth's features",
            icon: "globe.americas.fill",
            isPopular: true,
            isFree: true,
            forYouRank: 13,
            subtopics: [
                Subtopic(id: "countries", title: "Countries"),
                Subtopic(id: "mountains", title: "Mountains"),
                Subtopic(id: "rivers", title: "Rivers"),
                Subtopic(id: "deserts", title: "Deserts")
            ]
        ),
        Topic(
            id: "countries-cultures",
            title: "Countries & Cultures",
            subtitle: "People, traditions, and customs",
            icon: "globe.europe.africa.fill",
            isPopular: true,
            isFree: true,
            forYouRank: 14,
            subtopics: [
                Subtopic(id: "languages", title: "Languages"),
                Subtopic(id: "traditions", title: "Traditions"),
                Subtopic(id: "festivals", title: "Festivals"),
                Subtopic(id: "cuisine", title: "Cuisine")
            ]
        ),
        
        // Business & Finance
        Topic(
            id: "money",
            title: "Money",
            subtitle: "Personal finance and wealth",
            icon: "dollarsign.circle.fill",
            isPopular: true,
            isFree: true,
            forYouRank: 15,
            subtopics: [
                Subtopic(id: "saving", title: "Saving"),
                Subtopic(id: "investing", title: "Investing"),
                Subtopic(id: "credit", title: "Credit"),
                Subtopic(id: "budgeting", title: "Budgeting")
            ]
        ),
        Topic(
            id: "business",
            title: "Business",
            subtitle: "Entrepreneurship and growth",
            icon: "briefcase.fill",
            isPopular: true,
            isFree: true,
            forYouRank: 16,
            subtopics: [
                Subtopic(id: "startups", title: "Startups"),
                Subtopic(id: "marketing", title: "Marketing"),
                Subtopic(id: "leadership", title: "Leadership"),
                Subtopic(id: "strategy", title: "Strategy")
            ]
        ),
        Topic(
            id: "economics",
            title: "Economics",
            subtitle: "Markets, policy, and systems",
            icon: "chart.line.uptrend.xyaxis",
            isPopular: false,
            isFree: true,
            forYouRank: 17,
            subtopics: [
                Subtopic(id: "macroeconomics", title: "Macroeconomics"),
                Subtopic(id: "microeconomics", title: "Microeconomics"),
                Subtopic(id: "markets", title: "Markets"),
                Subtopic(id: "trade", title: "Trade")
            ]
        ),
        
        // Transportation & Sports
        Topic(
            id: "cars",
            title: "Cars",
            subtitle: "Automobiles, engines, and machines",
            icon: "car.fill",
            isPopular: true,
            isFree: true,
            forYouRank: 18,
            subtopics: [
                Subtopic(id: "supercars", title: "Supercars"),
                Subtopic(id: "evs", title: "Electric Vehicles"),
                Subtopic(id: "classic-cars", title: "Classic Cars"),
                Subtopic(id: "engines", title: "Engines")
            ]
        ),
        Topic(
            id: "aviation",
            title: "Aviation",
            subtitle: "Flight, aircraft, and aerospace",
            icon: "airplane",
            isPopular: false,
            isFree: true,
            forYouRank: 19,
            subtopics: [
                Subtopic(id: "airplanes", title: "Airplanes"),
                Subtopic(id: "helicopters", title: "Helicopters"),
                Subtopic(id: "spacecraft", title: "Spacecraft"),
                Subtopic(id: "pilots", title: "Pilots")
            ]
        ),
        Topic(
            id: "sports",
            title: "Sports",
            subtitle: "Records, trivia, and achievements",
            icon: "sportscourt.fill",
            isPopular: true,
            isFree: true,
            forYouRank: 20,
            subtopics: [
                Subtopic(id: "olympics", title: "Olympics"),
                Subtopic(id: "football", title: "Football"),
                Subtopic(id: "basketball", title: "Basketball"),
                Subtopic(id: "soccer", title: "Soccer")
            ]
        ),
        
        // Food & Culture
        Topic(
            id: "food",
            title: "Food",
            subtitle: "Nutrition, cuisine, and cooking",
            icon: "fork.knife",
            isPopular: true,
            isFree: true,
            forYouRank: 21,
            subtopics: [
                Subtopic(id: "nutrition", title: "Nutrition"),
                Subtopic(id: "cooking", title: "Cooking"),
                Subtopic(id: "cuisines", title: "Cuisines"),
                Subtopic(id: "healthy-eating", title: "Healthy Eating")
            ]
        ),
        Topic(
            id: "art-design",
            title: "Art & Design",
            subtitle: "Creativity, craft, and expression",
            icon: "paintpalette.fill",
            isPopular: false,
            isFree: true,
            forYouRank: 22,
            subtopics: [
                Subtopic(id: "painting", title: "Painting"),
                Subtopic(id: "sculpture", title: "Sculpture"),
                Subtopic(id: "architecture", title: "Architecture"),
                Subtopic(id: "digital-art", title: "Digital Art")
            ]
        ),
        Topic(
            id: "music",
            title: "Music",
            subtitle: "Songs, sounds, and instruments",
            icon: "music.note",
            isPopular: true,
            isFree: true,
            forYouRank: 23,
            subtopics: [
                Subtopic(id: "genres", title: "Genres"),
                Subtopic(id: "instruments", title: "Instruments"),
                Subtopic(id: "artists", title: "Artists"),
                Subtopic(id: "history", title: "Music History")
            ]
        ),
        Topic(
            id: "movies",
            title: "Movies",
            subtitle: "Films, pop culture, and entertainment",
            icon: "film.fill",
            isPopular: true,
            isFree: true,
            forYouRank: 24,
            subtopics: [
                Subtopic(id: "classics", title: "Classics"),
                Subtopic(id: "genres", title: "Genres"),
                Subtopic(id: "actors", title: "Actors"),
                Subtopic(id: "directors", title: "Directors")
            ]
        ),
        
        // Philosophy & Belief
        Topic(
            id: "religion-belief",
            title: "Religion & Belief",
            subtitle: "Faith, practice, and spirituality",
            icon: "book.fill",
            isPopular: false,
            isFree: true,
            forYouRank: 25,
            subtopics: [
                Subtopic(id: "christianity", title: "Christianity"),
                Subtopic(id: "islam", title: "Islam"),
                Subtopic(id: "buddhism", title: "Buddhism"),
                Subtopic(id: "judaism", title: "Judaism")
            ]
        ),
        Topic(
            id: "philosophy",
            title: "Philosophy",
            subtitle: "Ideas, inquiry, and wisdom",
            icon: "lightbulb.fill",
            isPopular: false,
            isFree: true,
            forYouRank: 26,
            subtopics: [
                Subtopic(id: "ethics", title: "Ethics"),
                Subtopic(id: "logic", title: "Logic"),
                Subtopic(id: "metaphysics", title: "Metaphysics"),
                Subtopic(id: "existentialism", title: "Existentialism")
            ]
        ),
        
        // Fun & Miscellaneous
        Topic(
            id: "weird-facts",
            title: "Weird Facts",
            subtitle: "Strange, surprising, and unusual",
            icon: "sparkles",
            isPopular: true,
            isFree: true,
            forYouRank: 27,
            subtopics: [
                Subtopic(id: "bizarre", title: "Bizarre"),
                Subtopic(id: "unexplained", title: "Unexplained"),
                Subtopic(id: "coincidences", title: "Coincidences"),
                Subtopic(id: "urban-legends", title: "Urban Legends")
            ]
        ),
        Topic(
            id: "did-you-know",
            title: "Did You Know?",
            subtitle: "General mix of interesting facts",
            icon: "questionmark.circle.fill",
            isPopular: true,
            isFree: true,
            forYouRank: 28,
            subtopics: [
                Subtopic(id: "general", title: "General"),
                Subtopic(id: "trivia", title: "Trivia"),
                Subtopic(id: "random", title: "Random"),
                Subtopic(id: "fun-facts", title: "Fun Facts")
            ]
        )
    ]
    
    // MARK: - Convenience Accessors
    static var popular: [Topic] {
        all.filter { $0.isPopular }
    }
    
    static var free: [Topic] {
        all.filter { $0.isFree }
    }
    
    static var forYou: [Topic] {
        all.filter { $0.forYouRank != nil }
            .sorted { ($0.forYouRank ?? Int.max) < ($1.forYouRank ?? Int.max) }
    }
    
    static func topic(withID id: String) -> Topic? {
        all.first { $0.id == id }
    }
}

