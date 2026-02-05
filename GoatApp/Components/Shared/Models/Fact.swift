//
//  Fact.swift
//  GoatApp
//
//  Fact data model
//

import Foundation
import WidgetKit

struct Fact: Identifiable, Codable, Hashable {
    let id: String
    let text: String
    let category: String
    let tags: [String]
    var author: String? = nil
    var source: String? = nil
    // Optional background style identifier (e.g., "gradient.blue", "paper", etc.)
    var backgroundStyle: String? = nil
    // Optional locally-tracked like count for MVP (we'll persist counts separately)
    var likeCount: Int? = nil
    // Marks if this fact was user-created within the app (MVP persistence)
    var userCreated: Bool? = nil
}

// MARK: - Fact Mode
enum FactMode: String, Codable {
    case random = "random"
    case favoritesOnly = "favoritesOnly"
    case mixed = "mixed"
}

// MARK: - Update Interval
enum UpdateInterval: String, Codable {
    case fifteenMinutes = "15m"
    case thirtyMinutes = "30m"
    case oneHour = "1h"
    case threeHours = "3h"
    case daily = "daily"
    
    var timeInterval: TimeInterval {
        switch self {
        case .fifteenMinutes: return 15 * 60
        case .thirtyMinutes: return 30 * 60
        case .oneHour: return 60 * 60
        case .threeHours: return 3 * 60 * 60
        case .daily: return 24 * 60 * 60
        }
    }
    
    var calendarComponent: Calendar.Component {
        switch self {
        case .fifteenMinutes, .thirtyMinutes, .oneHour, .threeHours:
            return .minute
        case .daily:
            return .day
        }
    }
    
    var componentValue: Int {
        switch self {
        case .fifteenMinutes: return 15
        case .thirtyMinutes: return 30
        case .oneHour: return 60
        case .threeHours: return 180
        case .daily: return 1
        }
    }
    
    var displayName: String {
        switch self {
        case .fifteenMinutes: return "15 minutes"
        case .thirtyMinutes: return "30 minutes"
        case .oneHour: return "1 hour"
        case .threeHours: return "3 hours"
        case .daily: return "Daily"
        }
    }
}

// MARK: - Widget Entry
struct WidgetEntry: TimelineEntry {
    let date: Date
    let facts: [Fact]
    let yearProgress: Double
    let batteryLevel: Double
}

