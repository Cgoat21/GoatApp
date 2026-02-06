//
//  WidgetDataStore.swift
//  GoatApp
//
//  Manages data sharing between app and widget via App Group
//

import Foundation

/// Stores and retrieves widget data from App Group UserDefaults
final class WidgetDataStore {
    static let shared = WidgetDataStore()
    
    private let appGroupID = "group.com.carson.goatapp"
    private let factsKey = "widget_facts"
    private let factOfDayKey = "widget_fact_of_day"
    
    private var defaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }
    
    private init() {}
    
    // MARK: - Facts
    
    /// Saves facts array to App Group storage
    func saveFacts(_ facts: [WidgetFact]) {
        guard let defaults = defaults else { return }
        
        if let data = try? JSONEncoder().encode(facts) {
            defaults.set(data, forKey: factsKey)
            defaults.synchronize()
        }
    }
    
    /// Loads facts array from App Group storage
    func loadFacts() -> [WidgetFact] {
        guard let defaults = defaults,
              let data = defaults.data(forKey: factsKey),
              let facts = try? JSONDecoder().decode([WidgetFact].self, from: data) else {
            return []
        }
        return facts
    }
    
    /// Gets a random fact from stored facts
    func getRandomFact() -> WidgetFact? {
        let facts = loadFacts()
        return facts.randomElement()
    }
    
    /// Gets fact of the day (deterministic based on date)
    func getFactOfDay() -> WidgetFact? {
        guard let defaults = defaults,
              let data = defaults.data(forKey: factOfDayKey),
              let fact = try? JSONDecoder().decode(WidgetFact.self, from: data) else {
            // Fallback to random fact
            return getRandomFact()
        }
        return fact
    }
    
    /// Saves fact of the day
    func saveFactOfDay(_ fact: WidgetFact) {
        guard let defaults = defaults,
              let data = try? JSONEncoder().encode(fact) else {
            return
        }
        defaults.set(data, forKey: factOfDayKey)
        defaults.synchronize()
    }
    
    // MARK: - Liked Facts
    
    private let likedFactsKey = "widget_liked_facts"
    private let likedFactsIndexKey = "widget_liked_facts_index"
    
    /// Saves liked facts array
    func saveLikedFacts(_ facts: [WidgetFact]) {
        guard let defaults = defaults,
              let data = try? JSONEncoder().encode(facts) else {
            return
        }
        defaults.set(data, forKey: likedFactsKey)
        defaults.synchronize()
    }
    
    /// Loads liked facts array
    func getLikedFacts() -> [WidgetFact] {
        guard let defaults = defaults,
              let data = defaults.data(forKey: likedFactsKey),
              let facts = try? JSONDecoder().decode([WidgetFact].self, from: data) else {
            return []
        }
        return facts
    }
    
    /// Gets current liked facts index
    func getLikedFactsIndex() -> Int {
        guard let defaults = defaults else { return 0 }
        return defaults.integer(forKey: likedFactsIndexKey)
    }
    
    /// Saves current liked facts index
    func saveLikedFactsIndex(_ index: Int) {
        guard let defaults = defaults else { return }
        defaults.set(index, forKey: likedFactsIndexKey)
        defaults.synchronize()
    }
    
    // MARK: - Random Facts Interval
    
    private let randomFactsIntervalKey = "widget_random_facts_interval"
    
    /// Gets random facts update interval in seconds (default: 1 hour)
    func getRandomFactsInterval() -> TimeInterval {
        guard let defaults = defaults else { return 3600 }
        let interval = defaults.double(forKey: randomFactsIntervalKey)
        return interval > 0 ? interval : 3600 // Default to 1 hour
    }
    
    /// Saves random facts update interval in seconds
    func saveRandomFactsInterval(_ interval: TimeInterval) {
        guard let defaults = defaults else { return }
        defaults.set(interval, forKey: randomFactsIntervalKey)
        defaults.synchronize()
    }
    
    // MARK: - Widget Appearance (per widget)
    
    private func appearanceKey(_ widgetKind: String, _ key: String) -> String {
        "widget_appearance_\(widgetKind)_\(key)"
    }
    
    /// Background style: "tertiary", "quaternary", "secondary", "mint", "indigo", "teal"
    func getWidgetBackgroundStyle(_ widgetKind: String) -> String {
        guard let defaults = defaults else { return "tertiary" }
        return defaults.string(forKey: appearanceKey(widgetKind, "background")) ?? "tertiary"
    }
    
    func saveWidgetBackgroundStyle(_ widgetKind: String, _ style: String) {
        guard let defaults = defaults else { return }
        defaults.set(style, forKey: appearanceKey(widgetKind, "background"))
        defaults.synchronize()
    }
    
    /// Accent color: "default", "mint", "blue", "purple", "orange"
    func getWidgetAccentColor(_ widgetKind: String) -> String {
        guard let defaults = defaults else { return "default" }
        return defaults.string(forKey: appearanceKey(widgetKind, "accent")) ?? "default"
    }
    
    func saveWidgetAccentColor(_ widgetKind: String, _ color: String) {
        guard let defaults = defaults else { return }
        defaults.set(color, forKey: appearanceKey(widgetKind, "accent"))
        defaults.synchronize()
    }
    
    /// Show header: bool
    func getWidgetShowHeader(_ widgetKind: String) -> Bool {
        guard let defaults = defaults else { return true }
        if defaults.object(forKey: appearanceKey(widgetKind, "showHeader")) == nil { return true }
        return defaults.bool(forKey: appearanceKey(widgetKind, "showHeader"))
    }
    
    func saveWidgetShowHeader(_ widgetKind: String, _ show: Bool) {
        guard let defaults = defaults else { return }
        defaults.set(show, forKey: appearanceKey(widgetKind, "showHeader"))
        defaults.synchronize()
    }
    
    /// Text weight: "regular", "medium", "semibold"
    func getWidgetTextWeight(_ widgetKind: String) -> String {
        guard let defaults = defaults else { return "regular" }
        return defaults.string(forKey: appearanceKey(widgetKind, "textWeight")) ?? "regular"
    }
    
    func saveWidgetTextWeight(_ widgetKind: String, _ weight: String) {
        guard let defaults = defaults else { return }
        defaults.set(weight, forKey: appearanceKey(widgetKind, "textWeight"))
        defaults.synchronize()
    }
}

