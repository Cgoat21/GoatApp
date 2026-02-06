//
//  LocalPersistence.swift
//  GoatApp
//
//  Helper for encoding/decoding data to UserDefaults
//

import Foundation

/// Keys for UserDefaults storage
enum LocalKeys {
    static let hasCompletedOnboarding = "hasCompletedOnboarding"
    static let selectedInterestTopicIDs = "selectedInterestTopicIDs"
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
    static let selectedTopicID = "selectedTopicID"
    static let selectedSubtopicID = "selectedSubtopicID"
    static let hasDismissedSyncBanner = "hasDismissedSyncBanner"
    static let hasTriggeredSyncBanner = "hasTriggeredSyncBanner"
    static let streakCount = "streakCount"
    static let streakCompletedDates = "streakCompletedDates"
    static let lastStreakCompletionDate = "lastStreakCompletionDate"
    static let profileBackgroundAssetName = "profileBackgroundAssetName"
    static let appBackgroundAssetName = "appBackgroundAssetName"
    static let premiumBackgroundAssetName = "premiumBackgroundAssetName"
    static let previewedCategoryIDs = "previewedCategoryIDs"
    static let clickedNewPillIDs = "clickedNewPillIDs"
    static let homeFeedSeenFactIDs = "homeFeedSeenFactIDs"
    /// Prefix for per-topic home feed seen fact IDs. Key = homeFeedSeenFactIDsPrefix + topicID.
    static let homeFeedSeenFactIDsPrefix = "homeFeedSeen_"
    /// Set to true after showing the first-share hint so we only show it once.
    static let hasShownFirstShareHint = "hasShownFirstShareHint"
}

/// Helper for persisting data to UserDefaults
enum LocalPersistence {
    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()
    
    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
    
    // MARK: - Codable Helpers
    
    /// Saves a Codable value to UserDefaults as JSON data
    /// - Parameters:
    ///   - value: The Codable value to save
    ///   - key: The UserDefaults key to store the value under
    static func saveCodable<T: Encodable>(_ value: T, key: String) {
        do {
            let data = try encoder.encode(value)
            UserDefaults.standard.set(data, forKey: key)
        } catch {
            print("⚠️ Failed to encode \(T.self) for key '\(key)': \(error)")
        }
    }
    
    /// Loads a Codable value from UserDefaults
    /// - Parameters:
    ///   - type: The type to decode to
    ///   - key: The UserDefaults key to load from
    /// - Returns: The decoded value, or nil if decoding fails or key doesn't exist
    static func loadCodable<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else {
            return nil
        }
        
        do {
            return try decoder.decode(type, from: data)
        } catch {
            print("⚠️ Failed to decode \(type) for key '\(key)': \(error)")
            return nil
        }
    }
    
    // MARK: - String Array Helpers
    
    /// Saves a String array to UserDefaults
    /// - Parameters:
    ///   - value: The array of strings to save
    ///   - key: The UserDefaults key to store the value under
    static func saveStringArray(_ value: [String], key: String) {
        UserDefaults.standard.set(value, forKey: key)
    }
    
    /// Loads a String array from UserDefaults
    /// - Parameter key: The UserDefaults key to load from
    /// - Returns: The array of strings, or nil if key doesn't exist
    static func loadStringArray(key: String) -> [String]? {
        // Check if the key exists first
        guard UserDefaults.standard.object(forKey: key) != nil else {
            return nil
        }
        // If key exists, return the array (even if empty)
        return UserDefaults.standard.stringArray(forKey: key) ?? []
    }
    
    // MARK: - Set<String> Helpers
    
    /// Saves a Set of Strings to UserDefaults (converts to array)
    /// - Parameters:
    ///   - value: The set of strings to save
    ///   - key: The UserDefaults key to store the value under
    static func saveStringSet(_ value: Set<String>, key: String) {
        saveStringArray(Array(value), key: key)
    }
    
    /// Loads a Set of Strings from UserDefaults
    /// - Parameter key: The UserDefaults key to load from
    /// - Returns: The set of strings, or nil if key doesn't exist
    static func loadStringSet(key: String) -> Set<String>? {
        // Check if key exists first (to distinguish between "not saved" and "saved as empty")
        guard UserDefaults.standard.object(forKey: key) != nil else {
            return nil
        }
        // Key exists, load the array (even if empty)
        if let array = loadStringArray(key: key) {
            return Set(array)
        } else {
            // Key exists but array couldn't be loaded, return empty set
            return Set<String>()
        }
    }
    
    // MARK: - Primitive Type Helpers
    
    /// Saves a Bool to UserDefaults
    /// - Parameters:
    ///   - value: The boolean value to save
    ///   - key: The UserDefaults key to store the value under
    static func saveBool(_ value: Bool, key: String) {
        UserDefaults.standard.set(value, forKey: key)
    }
    
    /// Loads a Bool from UserDefaults
    /// - Parameter key: The UserDefaults key to load from
    /// - Returns: The boolean value, or nil if key doesn't exist
    static func loadBool(key: String) -> Bool? {
        guard UserDefaults.standard.object(forKey: key) != nil else {
            return nil
        }
        return UserDefaults.standard.bool(forKey: key)
    }
    
    /// Saves a Double to UserDefaults
    /// - Parameters:
    ///   - value: The double value to save
    ///   - key: The UserDefaults key to store the value under
    static func saveDouble(_ value: Double, key: String) {
        UserDefaults.standard.set(value, forKey: key)
    }
    
    /// Loads a Double from UserDefaults
    /// - Parameter key: The UserDefaults key to load from
    /// - Returns: The double value, or nil if key doesn't exist
    static func loadDouble(key: String) -> Double? {
        guard UserDefaults.standard.object(forKey: key) != nil else {
            return nil
        }
        return UserDefaults.standard.double(forKey: key)
    }
    
    /// Saves a String to UserDefaults
    /// - Parameters:
    ///   - value: The string value to save
    ///   - key: The UserDefaults key to store the value under
    static func saveString(_ value: String, key: String) {
        UserDefaults.standard.set(value, forKey: key)
    }
    
    /// Loads a String from UserDefaults
    /// - Parameter key: The UserDefaults key to load from
    /// - Returns: The string value, or nil if key doesn't exist
    static func loadString(key: String) -> String? {
        return UserDefaults.standard.string(forKey: key)
    }
    
    // MARK: - Key Management
    
    /// Removes a value from UserDefaults
    /// - Parameter key: The UserDefaults key to remove
    static func remove(key: String) {
        UserDefaults.standard.removeObject(forKey: key)
    }
    
    /// Removes all app-specific keys from UserDefaults
    /// This resets all persisted data
    static func resetAll() {
        let keys = [
            LocalKeys.hasCompletedOnboarding,
            LocalKeys.selectedInterestTopicIDs,
            LocalKeys.selectedWallpaper,
            LocalKeys.selectedAppIconName,
            LocalKeys.likedFactIDs,
            LocalKeys.recentFactIDs,
            LocalKeys.collections,
            LocalKeys.userFacts,
            LocalKeys.preferredFontStyle,
            LocalKeys.textSizeScale,
            LocalKeys.hapticsEnabled,
            LocalKeys.showSourceLabels,
            LocalKeys.swipeTransitionStyle,
            LocalKeys.selectedTopicID,
            LocalKeys.selectedSubtopicID,
            LocalKeys.hasDismissedSyncBanner,
            LocalKeys.hasTriggeredSyncBanner,
            LocalKeys.streakCount,
            LocalKeys.streakCompletedDates,
            LocalKeys.lastStreakCompletionDate,
            LocalKeys.profileBackgroundAssetName,
            LocalKeys.appBackgroundAssetName,
            LocalKeys.premiumBackgroundAssetName,
            LocalKeys.previewedCategoryIDs,
            LocalKeys.clickedNewPillIDs,
            LocalKeys.homeFeedSeenFactIDs
        ]
        
        for key in keys {
            remove(key: key)
        }
    }
}

