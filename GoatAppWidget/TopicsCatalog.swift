//
//  TopicsCatalog.swift
//  GoatAppWidget
//
//  Simplified TopicsCatalog for widget use
//

import Foundation

/// Simplified topic catalog for widget (to avoid importing full catalog)
enum TopicsCatalog {
    struct Topic {
        let id: String
        let title: String
        let icon: String
    }
    
    /// Simplified topic lookup for widget
    static func topic(withID id: String) -> Topic? {
        let topics: [Topic] = [
            Topic(id: "science", title: "Science", icon: "atom"),
            Topic(id: "space", title: "Space", icon: "moon.stars.fill"),
            Topic(id: "technology", title: "Technology", icon: "laptopcomputer"),
            Topic(id: "human-body", title: "Human Body", icon: "figure.stand"),
            Topic(id: "psychology", title: "Psychology", icon: "brain.head.profile"),
            Topic(id: "animals", title: "Animals", icon: "pawprint.fill"),
            Topic(id: "ocean", title: "Ocean", icon: "water.waves"),
            Topic(id: "dinosaurs", title: "Dinosaurs", icon: "tortoise.fill"),
            Topic(id: "nature", title: "Nature", icon: "leaf.fill"),
            Topic(id: "weather", title: "Weather", icon: "cloud.sun.fill"),
            Topic(id: "history", title: "History", icon: "book.closed.fill"),
            Topic(id: "ancient-civilizations", title: "Ancient Civilizations", icon: "building.columns.fill"),
            Topic(id: "geography", title: "Geography", icon: "globe"),
            Topic(id: "countries-cultures", title: "Countries & Cultures", icon: "map.fill"),
            Topic(id: "money", title: "Money", icon: "dollarsign.circle.fill"),
            Topic(id: "business", title: "Business", icon: "briefcase.fill"),
            Topic(id: "economics", title: "Economics", icon: "chart.line.uptrend.xyaxis"),
            Topic(id: "cars", title: "Cars", icon: "car.fill"),
            Topic(id: "aviation", title: "Aviation", icon: "airplane"),
            Topic(id: "sports", title: "Sports", icon: "sportscourt.fill"),
            Topic(id: "food", title: "Food", icon: "fork.knife"),
            Topic(id: "art-design", title: "Art & Design", icon: "paintpalette.fill"),
            Topic(id: "music", title: "Music", icon: "music.note"),
            Topic(id: "movies", title: "Movies", icon: "film.fill"),
            Topic(id: "religion-belief", title: "Religion & Belief", icon: "hands.sparkles.fill"),
            Topic(id: "philosophy", title: "Philosophy", icon: "lightbulb.fill"),
            Topic(id: "weird-facts", title: "Weird Facts", icon: "exclamationmark.triangle.fill"),
            Topic(id: "did-you-know", title: "Did You Know", icon: "questionmark.circle.fill")
        ]
        
        return topics.first(where: { $0.id == id })
    }
    
    static let all: [Topic] = [
        Topic(id: "science", title: "Science", icon: "atom"),
        Topic(id: "space", title: "Space", icon: "moon.stars.fill"),
        Topic(id: "technology", title: "Technology", icon: "laptopcomputer"),
        Topic(id: "human-body", title: "Human Body", icon: "figure.stand"),
        Topic(id: "psychology", title: "Psychology", icon: "brain.head.profile"),
        Topic(id: "animals", title: "Animals", icon: "pawprint.fill"),
        Topic(id: "ocean", title: "Ocean", icon: "water.waves"),
        Topic(id: "dinosaurs", title: "Dinosaurs", icon: "tortoise.fill"),
        Topic(id: "nature", title: "Nature", icon: "leaf.fill"),
        Topic(id: "weather", title: "Weather", icon: "cloud.sun.fill"),
        Topic(id: "history", title: "History", icon: "book.closed.fill"),
        Topic(id: "ancient-civilizations", title: "Ancient Civilizations", icon: "building.columns.fill"),
        Topic(id: "geography", title: "Geography", icon: "globe"),
        Topic(id: "countries-cultures", title: "Countries & Cultures", icon: "map.fill"),
        Topic(id: "money", title: "Money", icon: "dollarsign.circle.fill"),
        Topic(id: "business", title: "Business", icon: "briefcase.fill"),
        Topic(id: "economics", title: "Economics", icon: "chart.line.uptrend.xyaxis"),
        Topic(id: "cars", title: "Cars", icon: "car.fill"),
        Topic(id: "aviation", title: "Aviation", icon: "airplane"),
        Topic(id: "sports", title: "Sports", icon: "sportscourt.fill"),
        Topic(id: "food", title: "Food", icon: "fork.knife"),
        Topic(id: "art-design", title: "Art & Design", icon: "paintpalette.fill"),
        Topic(id: "music", title: "Music", icon: "music.note"),
        Topic(id: "movies", title: "Movies", icon: "film.fill"),
        Topic(id: "religion-belief", title: "Religion & Belief", icon: "hands.sparkles.fill"),
        Topic(id: "philosophy", title: "Philosophy", icon: "lightbulb.fill"),
        Topic(id: "weird-facts", title: "Weird Facts", icon: "exclamationmark.triangle.fill"),
        Topic(id: "did-you-know", title: "Did You Know", icon: "questionmark.circle.fill")
    ]
}

