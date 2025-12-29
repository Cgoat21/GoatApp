//
//  DailyFactProvider.swift
//  GoatAppWidget
//
//  Timeline provider for daily fact widget (refreshes once per day)
//

import WidgetKit
import SwiftUI

/// Timeline provider that selects a fact once per day (deterministic)
struct DailyFactProvider: TimelineProvider {
    typealias Entry = RandomFactEntry
    
    func placeholder(in context: Context) -> RandomFactEntry {
        RandomFactEntry.placeholder()
    }
    
    func getSnapshot(in context: Context, completion: @escaping (RandomFactEntry) -> Void) {
        let entry = createEntry(for: Date())
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<RandomFactEntry>) -> Void) {
        var entries: [RandomFactEntry] = []
        let calendar = Calendar.current
        let currentDate = Date()
        
        // Create entries for the next 7 days (one per day)
        var entryDate = calendar.startOfDay(for: currentDate)
        let endDate = calendar.date(byAdding: .day, value: 7, to: entryDate) ?? entryDate
        
        while entryDate < endDate {
            let entry = createEntry(for: entryDate)
            entries.append(entry)
            
            // Advance by one day
            entryDate = calendar.date(byAdding: .day, value: 1, to: entryDate) ?? endDate
        }
        
        // Reload policy: refresh at midnight
        let tomorrow = calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate)
        let timeline = Timeline(entries: entries, policy: .after(tomorrow))
        completion(timeline)
    }
    
    /// Creates a timeline entry with a daily fact (deterministic based on date)
    /// - Parameter date: The date for this entry
    /// - Returns: A RandomFactEntry with a fact selected based on the date
    private func createEntry(for date: Date) -> RandomFactEntry {
        let provider = DailyFactProviderType()
        if let fact = provider.loadFact(topicID: nil) {
            return RandomFactEntry(
                date: date,
                factText: fact.text,
                topicID: fact.topicID,
                factID: fact.id
            )
        } else {
            // Fallback if no facts are available
            return RandomFactEntry(
                date: date,
                factText: "No facts available. Check your interests in the app.",
                topicID: "general",
                factID: "fallback_1"
            )
        }
    }
}

