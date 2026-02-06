//
//  FactOfDayProvider.swift
//  Widget
//
//  Timeline provider for Fact of the Day widget
//

import WidgetKit
import Foundation

struct FactOfDayProvider: TimelineProvider {
    func placeholder(in context: Context) -> FactWidgetEntry {
        FactWidgetEntry(
            date: Date(),
            fact: WidgetFact(
                id: "placeholder",
                text: "Honey never spoils. Archaeologists have found 3000-year-old honey that's still edible.",
                category: "Food"
            ),
            widgetType: .factOfDay,
            nextUpdateDate: Calendar.current.startOfDay(for: Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()),
            likedFacts: nil,
            currentIndex: nil
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (FactWidgetEntry) -> Void) {
        let fact = WidgetDataStore.shared.getFactOfDay() ??
                   WidgetFact(id: "fallback", text: "Open GoatApp to sync facts", category: nil)
        
        let tomorrow = Calendar.current.startOfDay(for: Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date())
        
        let entry = FactWidgetEntry(
            date: Date(),
            fact: fact,
            widgetType: .factOfDay,
            nextUpdateDate: tomorrow,
            likedFacts: nil,
            currentIndex: nil
        )
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<FactWidgetEntry>) -> Void) {
        let fact = WidgetDataStore.shared.getFactOfDay() ??
                   WidgetFact(id: "fallback", text: "Open GoatApp to sync facts", category: nil)
        
        // Calculate next midnight (when fact of day updates)
        let calendar = Calendar.current
        let now = Date()
        let tomorrow = calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: now) ?? now)
        
        let entry = FactWidgetEntry(
            date: now,
            fact: fact,
            widgetType: .factOfDay,
            nextUpdateDate: tomorrow,
            likedFacts: nil,
            currentIndex: nil
        )
        
        // Update at midnight
        let timeline = Timeline(entries: [entry], policy: .after(tomorrow))
        completion(timeline)
    }
}

