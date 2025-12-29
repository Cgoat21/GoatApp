//
//  RandomFactEntry.swift
//  GoatAppWidget
//
//  Timeline entry model for the random fact widget
//

import WidgetKit

/// Timeline entry for the random fact widget
struct RandomFactEntry: TimelineEntry {
    let date: Date
    let factText: String
    let topicID: String
    let factID: String
    
    /// Creates a placeholder entry for previews
    static func placeholder() -> RandomFactEntry {
        RandomFactEntry(
            date: Date(),
            factText: "Octopuses have three hearts and blue blood.",
            topicID: "animals",
            factID: "placeholder_1"
        )
    }
}

