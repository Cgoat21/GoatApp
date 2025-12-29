//
//  SharedStorage.swift
//  GoatAppWidget
//
//  Shared storage for App Groups (used by widget)
//

import Foundation

/// Shared storage utility for App Groups
/// Allows the main app and widget extension to share data
enum SharedStorage {
    /// App Group identifier (must match in both app and widget targets)
    static let appGroupIdentifier = "group.com.carson.goatapp"
    
    /// Shared UserDefaults instance for the App Group
    static var defaults: UserDefaults {
        guard let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier) else {
            // Fallback to standard UserDefaults if App Group not configured
            print("⚠️ [Widget] Failed to create shared UserDefaults. Using standard UserDefaults.")
            return UserDefaults.standard
        }
        return sharedDefaults
    }
    
    // MARK: - Keys
    
    enum Keys {
        static let selectedInterestTopicIDs = "selectedInterestTopicIDs"
        static let lastWidgetFactID = "lastWidgetFactID"
    }
    
    // MARK: - Interest Topics
    
    /// Loads selected interest topic IDs from shared storage
    /// - Returns: Set of topic IDs, or empty set if not found
    static func loadSelectedInterests() -> Set<String> {
        guard let array = defaults.array(forKey: Keys.selectedInterestTopicIDs) as? [String] else {
            return []
        }
        return Set(array)
    }
    
    // MARK: - Last Widget Fact
    
    /// Saves the last fact ID shown in the widget (to avoid immediate repeats)
    /// - Parameter factID: The fact ID to save
    static func saveLastWidgetFactID(_ factID: String) {
        defaults.set(factID, forKey: Keys.lastWidgetFactID)
        defaults.synchronize()
    }
    
    /// Loads the last fact ID shown in the widget
    /// - Returns: The last fact ID, or nil if not found
    static func loadLastWidgetFactID() -> String? {
        return defaults.string(forKey: Keys.lastWidgetFactID)
    }
}

