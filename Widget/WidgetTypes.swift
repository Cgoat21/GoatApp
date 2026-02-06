//
//  WidgetTypes.swift
//  Widget
//
//  Defines the three widget types: Fact of Day, Liked Facts, Random Facts
//

import Foundation
import WidgetKit

// MARK: - Widget Entry

/// Shared entry structure for all widget types
struct FactWidgetEntry: TimelineEntry {
    let date: Date
    let fact: WidgetFact
    let widgetType: WidgetType
    let nextUpdateDate: Date? // For countdown display
    let likedFacts: [WidgetFact]? // For liked facts widget
    let currentIndex: Int? // For liked facts navigation
}

// MARK: - Widget Type

enum WidgetType: String, Codable {
    case factOfDay = "factOfDay"
    case likedFacts = "likedFacts"
    case randomFacts = "randomFacts"
    
    var displayName: String {
        switch self {
        case .factOfDay: return "Fact of the Day"
        case .likedFacts: return "Liked Facts"
        case .randomFacts: return "Random Facts"
        }
    }
}

