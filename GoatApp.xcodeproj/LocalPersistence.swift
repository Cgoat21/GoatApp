//  LocalPersistence.swift
//  GoatApp
//
//  Lightweight wrapper over UserDefaults used across the app.

import Foundation

enum LocalKeys {
    static let hasCompletedOnboarding = "hasCompletedOnboarding"
    static let selectedInterestTopicIDs = "selectedInterestTopicIDs"
    static let selectedTopicID = "selectedTopicID"
    static let selectedSubtopicID = "selectedSubtopicID"
    static let selectedWallpaper = "selectedWallpaper"
    static let selectedAppIconName = "selectedAppIconName"
    static let likedFactIDs = "likedFactIDs"
    static let recentFactIDs = "recentFactIDs"
    static let collections = "collections"
    static let userFacts = "userFacts"
    static let preferredFontStyle = "preferredFontStyle"
    static let textSizeScale = "textSizeScale"
    static let hapticsEnabled = "hapticsEnabled"
    static let showSourceLabels = "showSourceLabels"
    static let swipeTransitionStyle = "swipeTransitionStyle"
    static let hasDismissedSyncBanner = "hasDismissedSyncBanner"
    static let hasTriggeredSyncBanner = "hasTriggeredSyncBanner"
    static let streakCount = "streakCount"
    static let streakCompletedDates = "streakCompletedDates"
    static let lastStreakCompletionDate = "lastStreakCompletionDate"
}

enum LocalPersistence {
    private static var defaults: UserDefaults { .standard }
    
    static func saveBool(_ value: Bool, key: String) { defaults.set(value, forKey: key) }
    static func loadBool(key: String) -> Bool? { defaults.object(forKey: key) as? Bool }
    
    static func saveString(_ value: String, key: String) { defaults.set(value, forKey: key) }
    static func loadString(key: String) -> String? { defaults.string(forKey: key) }
    
    static func saveDouble(_ value: Double, key: String) { defaults.set(value, forKey: key) }
    static func loadDouble(key: String) -> Double? { defaults.object(forKey: key) as? Double }
    
    static func saveStringArray(_ value: [String], key: String) {
        defaults.set(value, forKey: key)
    }
    static func loadStringArray(key: String) -> [String]? {
        defaults.stringArray(forKey: key)
    }
    
    static func saveStringSet(_ value: Set<String>, key: String) {
        defaults.set(Array(value), forKey: key)
    }
    static func loadStringSet(key: String) -> Set<String>? {
        if let arr = defaults.array(forKey: key) as? [String] { return Set(arr) }
        return nil
    }
    
    static func saveCodable<T: Codable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            defaults.set(data, forKey: key)
        }
    }
    static func loadCodable<T: Codable>(_ type: T.Type, key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
    
    static func remove(key: String) { defaults.removeObject(forKey: key) }
    
    static func resetAll() {
        for (key, _) in defaults.dictionaryRepresentation() {
            defaults.removeObject(forKey: key)
        }
    }
}
