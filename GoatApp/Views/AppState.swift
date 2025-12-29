import Foundation
import SwiftUI
import Combine
#if canImport(WidgetKit)
import WidgetKit
#endif

public final class AppState: ObservableObject {
    // MARK: - Published State (Spec)
    @Published public var selectedWallpaper: String = "wallpaper_default"
    @Published public var selectedTopicID: String? = nil
    @Published public var selectedSubtopicID: String? = nil
    @Published public var likedFactIDs: Set<String> = []
    @Published public var recentFactIDs: [String] = [] // keep last 50
    @Published public var collections: [FactCollection] = []
    @Published public var userFacts: [FactItem] = []

    // Extra flag kept for current UI placeholders (PremiumView/AccountView)
    @Published public var isPremium: Bool = false

    // MARK: - Onboarding & Personalization
    @Published public var hasCompletedOnboarding: Bool = false
    @Published public var selectedInterestTopicIDs: Set<String> = []
    
    // Rule: If selectedInterestTopicIDs is empty, treat as "All Topics"
    // This means the feed should show content from all available topics
    // when no specific interests are selected.
    
    // MARK: - Customization
    @Published public var selectedAppIconName: String? = nil // nil = default icon
    @Published public var preferredFontStyle: FontStyle = .default
    @Published public var showSourceLabels: Bool = true
    @Published public var hapticsEnabled: Bool = true
    @Published public var textSizeScale: Double = 1.0 // 0.85-1.25
    @Published public var swipeTransitionStyle: SwipeTransitionStyle = .slide
    
    // MARK: - Sync Banner
    @Published public var shouldShowSyncBanner: Bool = false
    @Published public var hasDismissedSyncBanner: Bool = false
    @Published public var hasTriggeredSyncBanner: Bool = false
    
    // MARK: - Streak Tracking
    @Published public var streakCount: Int = 0
    @Published public var streakCompletedDates: Set<String> = [] // "YYYY-MM-DD"
    @Published public var lastStreakCompletionDate: String? = nil // "YYYY-MM-DD"

    public init() {
        // Set default values first
        restoreFromDisk()
    }
    
    // MARK: - Persistence
    
    /// Saves all current state to UserDefaults
    func persistToDisk() {
        // Onboarding & Personalization
        LocalPersistence.saveBool(hasCompletedOnboarding, key: LocalKeys.hasCompletedOnboarding)
        LocalPersistence.saveStringSet(selectedInterestTopicIDs, key: LocalKeys.selectedInterestTopicIDs)
        
        // Feed Filters
        if let topicID = selectedTopicID {
            LocalPersistence.saveString(topicID, key: LocalKeys.selectedTopicID)
        } else {
            LocalPersistence.remove(key: LocalKeys.selectedTopicID)
        }
        
        if let subtopicID = selectedSubtopicID {
            LocalPersistence.saveString(subtopicID, key: LocalKeys.selectedSubtopicID)
        } else {
            LocalPersistence.remove(key: LocalKeys.selectedSubtopicID)
        }
        
        // Wallpaper & App Icon
        LocalPersistence.saveString(selectedWallpaper, key: LocalKeys.selectedWallpaper)
        LocalPersistence.saveString(selectedAppIconName ?? "", key: LocalKeys.selectedAppIconName)
        
        // Likes & Recents
        LocalPersistence.saveStringSet(likedFactIDs, key: LocalKeys.likedFactIDs)
        LocalPersistence.saveStringArray(recentFactIDs, key: LocalKeys.recentFactIDs)
        
        // Collections
        LocalPersistence.saveCodable(collections, key: LocalKeys.collections)
        
        // User Facts
        LocalPersistence.saveCodable(userFacts, key: LocalKeys.userFacts)
        
        // Customization Settings
        LocalPersistence.saveCodable(preferredFontStyle, key: LocalKeys.preferredFontStyle)
        LocalPersistence.saveDouble(textSizeScale, key: LocalKeys.textSizeScale)
        LocalPersistence.saveBool(hapticsEnabled, key: LocalKeys.hapticsEnabled)
        LocalPersistence.saveBool(showSourceLabels, key: LocalKeys.showSourceLabels)
        LocalPersistence.saveCodable(swipeTransitionStyle, key: LocalKeys.swipeTransitionStyle)
        
        // Sync Banner State
        LocalPersistence.saveBool(hasDismissedSyncBanner, key: LocalKeys.hasDismissedSyncBanner)
        LocalPersistence.saveBool(hasTriggeredSyncBanner, key: LocalKeys.hasTriggeredSyncBanner)
        
        // Streak Tracking
        LocalPersistence.saveDouble(Double(streakCount), key: LocalKeys.streakCount)
        LocalPersistence.saveStringSet(streakCompletedDates, key: LocalKeys.streakCompletedDates)
        LocalPersistence.saveString(lastStreakCompletionDate ?? "", key: LocalKeys.lastStreakCompletionDate)
    }
    
    /// Restores all persisted values from UserDefaults
    /// If a value doesn't exist in UserDefaults, the default value set in property initialization is used
    func restoreFromDisk() {
        print("📦 Restoring AppState from disk...")
        
        // Onboarding & Personalization
        if let hasCompleted = LocalPersistence.loadBool(key: LocalKeys.hasCompletedOnboarding) {
            hasCompletedOnboarding = hasCompleted
            print("✅ Restored hasCompletedOnboarding: \(hasCompleted)")
        } else {
            print("⚠️ No saved value for hasCompletedOnboarding, using default: false")
        }
        
        if let interestIDs = LocalPersistence.loadStringSet(key: LocalKeys.selectedInterestTopicIDs) {
            selectedInterestTopicIDs = interestIDs
            // Sync to shared storage for widget (but don't reload timelines on app launch)
            SharedStorage.saveSelectedInterests(interestIDs)
            print("✅ Restored selectedInterestTopicIDs: \(interestIDs.count) topics")
        } else {
            print("⚠️ No saved value for selectedInterestTopicIDs, using default: []")
        }
        
        // Feed Filters
        selectedTopicID = LocalPersistence.loadString(key: LocalKeys.selectedTopicID)
        selectedSubtopicID = LocalPersistence.loadString(key: LocalKeys.selectedSubtopicID)
        if selectedTopicID != nil || selectedSubtopicID != nil {
            print("✅ Restored feed filters: topic=\(selectedTopicID ?? "nil"), subtopic=\(selectedSubtopicID ?? "nil")")
        }
        
        // Wallpaper & App Icon
        if let wallpaper = LocalPersistence.loadString(key: LocalKeys.selectedWallpaper) {
            selectedWallpaper = wallpaper
            print("✅ Restored selectedWallpaper: \(wallpaper)")
        } else {
            print("⚠️ No saved value for selectedWallpaper, using default: wallpaper_default")
        }
        
        if let appIconName = LocalPersistence.loadString(key: LocalKeys.selectedAppIconName) {
            selectedAppIconName = appIconName.isEmpty ? nil : appIconName
            print("✅ Restored selectedAppIconName: \(selectedAppIconName ?? "nil")")
        }
        
        // Likes & Recents
        if let likedIDs = LocalPersistence.loadStringSet(key: LocalKeys.likedFactIDs) {
            likedFactIDs = likedIDs
            print("✅ Restored likedFactIDs: \(likedIDs.count) likes")
        } else {
            print("⚠️ No saved value for likedFactIDs, using default: []")
        }
        
        if let recentIDs = LocalPersistence.loadStringArray(key: LocalKeys.recentFactIDs) {
            recentFactIDs = recentIDs
            print("✅ Restored recentFactIDs: \(recentIDs.count) recents")
        } else {
            print("⚠️ No saved value for recentFactIDs, using default: []")
        }
        
        // Collections
        if let savedCollections = LocalPersistence.loadCodable([FactCollection].self, key: LocalKeys.collections) {
            collections = savedCollections
            print("✅ Restored collections: \(savedCollections.count) collections")
        } else {
            print("⚠️ Failed to restore collections from key '\(LocalKeys.collections)', using default: []")
        }
        
        // User Facts
        if let savedUserFacts = LocalPersistence.loadCodable([FactItem].self, key: LocalKeys.userFacts) {
            userFacts = savedUserFacts
            print("✅ Restored userFacts: \(savedUserFacts.count) facts")
        } else {
            print("⚠️ Failed to restore userFacts from key '\(LocalKeys.userFacts)', using default: []")
        }
        
        // Customization Settings
        if let fontStyle = LocalPersistence.loadCodable(FontStyle.self, key: LocalKeys.preferredFontStyle) {
            preferredFontStyle = fontStyle
            print("✅ Restored preferredFontStyle: \(fontStyle.rawValue)")
        } else {
            print("⚠️ Failed to restore preferredFontStyle from key '\(LocalKeys.preferredFontStyle)', using default: .default")
        }
        
        if let textScale = LocalPersistence.loadDouble(key: LocalKeys.textSizeScale) {
            textSizeScale = textScale
            print("✅ Restored textSizeScale: \(textScale)")
        } else {
            print("⚠️ No saved value for textSizeScale, using default: 1.0")
        }
        
        if let haptics = LocalPersistence.loadBool(key: LocalKeys.hapticsEnabled) {
            hapticsEnabled = haptics
            print("✅ Restored hapticsEnabled: \(haptics)")
        } else {
            print("⚠️ No saved value for hapticsEnabled, using default: true")
        }
        
        if let showSources = LocalPersistence.loadBool(key: LocalKeys.showSourceLabels) {
            showSourceLabels = showSources
            print("✅ Restored showSourceLabels: \(showSources)")
        } else {
            print("⚠️ No saved value for showSourceLabels, using default: true")
        }
        
        if let transitionStyle = LocalPersistence.loadCodable(SwipeTransitionStyle.self, key: LocalKeys.swipeTransitionStyle) {
            swipeTransitionStyle = transitionStyle
            print("✅ Restored swipeTransitionStyle: \(transitionStyle.rawValue)")
        } else {
            print("⚠️ Failed to restore swipeTransitionStyle from key '\(LocalKeys.swipeTransitionStyle)', using default: .slide")
        }
        
        // Sync Banner State
        if let dismissed = LocalPersistence.loadBool(key: LocalKeys.hasDismissedSyncBanner) {
            hasDismissedSyncBanner = dismissed
        }
        
        if let triggered = LocalPersistence.loadBool(key: LocalKeys.hasTriggeredSyncBanner) {
            hasTriggeredSyncBanner = triggered
        }
        
        // Streak Tracking
        if let count = LocalPersistence.loadDouble(key: LocalKeys.streakCount) {
            streakCount = Int(count)
            print("✅ Restored streakCount: \(streakCount)")
        }
        
        if let dates = LocalPersistence.loadStringSet(key: LocalKeys.streakCompletedDates) {
            streakCompletedDates = dates
            print("✅ Restored streakCompletedDates: \(dates.count) dates")
        }
        
        if let lastDate = LocalPersistence.loadString(key: LocalKeys.lastStreakCompletionDate), !lastDate.isEmpty {
            lastStreakCompletionDate = lastDate
            print("✅ Restored lastStreakCompletionDate: \(lastDate)")
        }
        
        print("📦 AppState restoration complete")
    }

    // MARK: - Spec Methods
    public func setWallpaper(_ assetName: String) {
        selectedWallpaper = assetName
        persistToDisk()
    }

    public func setFeedFilter(topicID: String?, subtopicID: String?) {
        selectedTopicID = topicID
        selectedSubtopicID = subtopicID
        persistToDisk()
    }
    
    // MARK: - Onboarding & Interest Management
    /// Completes onboarding and sets initial user interests
    /// - Parameter interests: Set of topic IDs the user is interested in
    public func completeOnboarding(with interests: Set<String>) {
        selectedInterestTopicIDs = interests
        hasCompletedOnboarding = true
        syncInterestsToWidget()
        persistToDisk()
    }
    
    /// Replaces the current set of interest topic IDs
    /// - Parameter interests: New set of topic IDs to replace existing interests
    public func setInterests(_ interests: Set<String>) {
        selectedInterestTopicIDs = interests
        syncInterestsToWidget()
        persistToDisk()
    }
    
    /// Updates interests by adding and/or removing topic IDs
    /// - Parameters:
    ///   - add: Set of topic IDs to add to interests
    ///   - remove: Set of topic IDs to remove from interests
    public func updateInterests(add: Set<String>, remove: Set<String>) {
        selectedInterestTopicIDs.formUnion(add)
        selectedInterestTopicIDs.subtract(remove)
        syncInterestsToWidget()
        persistToDisk()
    }
    
    /// Syncs selected interests to shared storage and optionally reloads widget timeline
    /// - Parameter reloadTimelines: Whether to reload widget timelines (default: true)
    /// Set to false when restoring from disk to prevent automatic widget appearance
    private func syncInterestsToWidget(reloadTimelines: Bool = true) {
        // Save to shared storage for widget access
        SharedStorage.saveSelectedInterests(selectedInterestTopicIDs)
        
        // Only reload widget timelines if requested and user has already added widgets
        // This prevents widgets from appearing automatically on app launch
        #if canImport(WidgetKit)
        if reloadTimelines {
            // Only reload when interests are actively changed by the user
            // (not during app restore)
            WidgetCenter.shared.reloadAllTimelines()
        }
        #endif
    }

    public func toggleLike(factID: String) {
        let wasLiked = likedFactIDs.contains(factID)
        if wasLiked {
            likedFactIDs.remove(factID)
        } else {
            likedFactIDs.insert(factID)
            // Trigger banner if this is the first like
            if likedFactIDs.count == 1 {
                triggerSyncBannerIfEligible()
            }
        }
        persistToDisk()
    }
    
    public func clearLikes() {
        likedFactIDs.removeAll()
        persistToDisk()
    }

    public func pushRecent(factID: String) {
        // de-dupe then push to front, cap at 50
        recentFactIDs.removeAll { $0 == factID }
        recentFactIDs.insert(factID, at: 0)
        if recentFactIDs.count > 50 {
            recentFactIDs.removeLast(recentFactIDs.count - 50)
        }
        persistToDisk()
    }
    
    public func removeRecent(factID: String) {
        recentFactIDs.removeAll { $0 == factID }
        persistToDisk()
    }

    public func createCollection(name: String) {
        let collection = FactCollection(id: UUID(), name: name, factIDs: [], createdAt: Date())
        collections.append(collection)
        // Trigger banner if this is the first collection
        if collections.count == 1 {
            triggerSyncBannerIfEligible()
        }
        persistToDisk()
    }

    public func renameCollection(id: UUID, name: String) {
        guard let idx = collections.firstIndex(where: { $0.id == id }) else { return }
        collections[idx].name = name
        persistToDisk()
    }

    public func deleteCollection(id: UUID) {
        collections.removeAll { $0.id == id }
        persistToDisk()
    }

    public func addFactToCollection(collectionID: UUID, factID: String) {
        guard let idx = collections.firstIndex(where: { $0.id == collectionID }) else { return }
        // Dedupe: don't add if already exists
        if !collections[idx].factIDs.contains(factID) {
            // Insert at index 0 so newest saved items appear first
            collections[idx].factIDs.insert(factID, at: 0)
        }
        persistToDisk()
    }

    public func removeFactFromCollection(collectionID: UUID, factID: String) {
        guard let idx = collections.firstIndex(where: { $0.id == collectionID }) else { return }
        collections[idx].factIDs.removeAll { $0 == factID }
        persistToDisk()
    }
    
    // MARK: - Collection Convenience Helpers
    public func isFact(_ factID: String, in collectionID: UUID) -> Bool {
        guard let collection = collections.first(where: { $0.id == collectionID }) else { return false }
        return collection.factIDs.contains(factID)
    }
    
    public func collectionCount(for factID: String) -> Int {
        collections.reduce(0) { count, collection in
            count + (collection.factIDs.contains(factID) ? 1 : 0)
        }
    }

    public func addUserFact(text: String, topicID: String, subtopicID: String?) {
        let item = FactItem(
            id: UUID().uuidString,
            topicID: topicID,
            subtopicID: subtopicID,
            text: text,
            source: nil,
            isUserCreated: true,
            createdAt: Date()
        )
        userFacts.append(item)
        persistToDisk()
    }
    
    public func updateUserFact(id: String, newText: String, topicID: String, subtopicID: String?) {
        guard let index = userFacts.firstIndex(where: { $0.id == id }) else { return }
        let existingFact = userFacts[index]
        let updatedFact = FactItem(
            id: existingFact.id,
            topicID: topicID,
            subtopicID: subtopicID,
            text: newText,
            source: existingFact.source,
            isUserCreated: true,
            createdAt: existingFact.createdAt // Preserve original creation date
        )
        userFacts[index] = updatedFact
        persistToDisk()
    }

    public func deleteUserFact(id: String) {
        userFacts.removeAll { $0.id == id }
        persistToDisk()
    }

    // MARK: - Customization Setters
    public func setAppIcon(_ iconName: String?) {
        selectedAppIconName = iconName
        persistToDisk()
    }
    
    public func setPreferredFontStyle(_ style: FontStyle) {
        preferredFontStyle = style
        persistToDisk()
    }
    
    public func setShowSourceLabels(_ enabled: Bool) {
        showSourceLabels = enabled
        persistToDisk()
    }
    
    public func setHapticsEnabled(_ enabled: Bool) {
        hapticsEnabled = enabled
        persistToDisk()
    }
    
    public func setTextSizeScale(_ scale: Double) {
        textSizeScale = max(0.85, min(1.25, scale)) // Clamp to valid range
        persistToDisk()
    }
    
    public func setSwipeTransitionStyle(_ style: SwipeTransitionStyle) {
        swipeTransitionStyle = style
        persistToDisk()
    }
    
    // MARK: - Sync Banner Helpers
    /// Triggers the sync banner if eligible (checks dismissal/trigger flags only)
    /// Call this from UI layer after checking if user is signed in
    public func triggerSyncBannerIfEligible() {
        // Don't trigger if already dismissed or already triggered
        guard !hasDismissedSyncBanner, !hasTriggeredSyncBanner else { return }
        shouldShowSyncBanner = true
        hasTriggeredSyncBanner = true
        persistToDisk()
    }
    
    /// Dismisses the sync banner permanently
    public func dismissSyncBanner() {
        shouldShowSyncBanner = false
        hasDismissedSyncBanner = true
        persistToDisk()
    }
    
    // MARK: - Streak Management
    
    /// Marks today's streak as completed
    /// Call this when user performs the streak action (e.g., first swipe of the day)
    public func markTodayStreakCompleted() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let todayString = formatter.string(from: today)
        
        // Check if already completed today
        guard !streakCompletedDates.contains(todayString) else {
            return // Already completed today
        }
        
        // Calculate streak count before adding today
        let previousLastDate = lastStreakCompletionDate
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today) ?? today
        
        if let lastDateString = previousLastDate,
           let lastDate = formatter.date(from: lastDateString) {
            if calendar.isDate(lastDate, inSameDayAs: yesterday) {
                // Yesterday was completed, increment streak
                streakCount += 1
            } else if calendar.isDate(lastDate, inSameDayAs: today) {
                // Same day, don't increment (shouldn't happen due to guard)
            } else {
                // Missed yesterday, reset to 1
                streakCount = 1
            }
        } else {
            // First time, start streak at 1
            streakCount = 1
        }
        
        // Add today to completed dates
        streakCompletedDates.insert(todayString)
        lastStreakCompletionDate = todayString
        
        persistToDisk()
    }
    
    /// Checks if a date string is in the completed dates set
    /// - Parameter dateString: Date string in "YYYY-MM-DD" format
    /// - Returns: True if the date is completed
    public func isDateCompleted(_ dateString: String) -> Bool {
        return streakCompletedDates.contains(dateString)
    }

    // MARK: - Compatibility helpers (used by existing UI)
    public func isLiked(id: String) -> Bool { likedFactIDs.contains(id) }
    public func toggleLike(id: String) { toggleLike(factID: id) }
}

// MARK: - Font Style Enum
public enum FontStyle: String, CaseIterable, Codable {
    case `default` = "Default"
    case serif = "Serif"
    case rounded = "Rounded"
    
    public var design: Font.Design {
        switch self {
        case .default: return .default
        case .serif: return .serif
        case .rounded: return .rounded
        }
    }
}

// MARK: - Swipe Transition Style Enum
public enum SwipeTransitionStyle: String, CaseIterable, Codable {
    case fade = "Fade"
    case slide = "Slide"
    
    public var transition: AnyTransition {
        switch self {
        case .fade:
            return .opacity
        case .slide:
            return .opacity.combined(with: .move(edge: .bottom))
        }
    }
}
