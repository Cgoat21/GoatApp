import Foundation
import SwiftUI
import Combine
import WidgetKit

public final class AppState: ObservableObject {
    // MARK: - Published State (Spec)
    @Published public var selectedWallpaper: String = WallpaperCatalog.defaultFreeAssetName
    @Published public var selectedTopicID: String? = nil
    @Published public var selectedSubtopicID: String? = nil
    @Published public var likedFactIDs: Set<String> = []
    @Published public var recentFactIDs: [String] = []
    @Published public var collections: [FactCollection] = []
    @Published public var userFacts: [FactItem] = []

    // Extra flag kept for current UI placeholders (PremiumView/AccountView)
    @Published public var isPremium: Bool = false

    // MARK: - Onboarding & Personalization
    @Published public var hasCompletedOnboarding: Bool = false
    @Published public var selectedInterestTopicIDs: Set<String> = []
    @Published public var previewedCategoryIDs: Set<String> = [] // Track which premium categories have been previewed
    
    /// Topic IDs that count as General. Non-premium users can only have this in preferences.
    static let generalTopicIDs: Set<String> = ["general"]
    
    /// Maximum number of recent facts to keep
    static let recentFactsMaxCount = 30
    
    // Non-premium: preferences are always General only and auto-equipped. Premium: user can select any preferences.
    
    // MARK: - Customization
    @Published public var selectedAppIconName: String? = nil // nil = default icon
    @Published public var profileBackgroundAssetName: String? = nil // Profile page background image
    @Published public var appBackgroundAssetName: String = "bg_app_light" // Global background for all destination pages
    @Published public var premiumBackgroundAssetName: String? = nil // Premium/Paywall page background image (optional, falls back to appBackgroundAssetName)
    @Published public var preferredFontStyle: FontStyle = .default
    @Published public var showSourceLabels: Bool = true
    @Published public var hapticsEnabled: Bool = true
    @Published public var textSizeScale: Double = 1.0 // 0.85-1.25
    @Published public var swipeTransitionStyle: SwipeTransitionStyle = .slide
    
    // MARK: - New Pills (home page)
    /// IDs of "NEW" pills that have been clicked; once clicked, never shown again (first-download only).
    @Published public var clickedNewPillIDs: Set<String> = []

    // MARK: - Sync Banner
    @Published public var shouldShowSyncBanner: Bool = false
    @Published public var hasDismissedSyncBanner: Bool = false
    @Published public var hasTriggeredSyncBanner: Bool = false
    
    // MARK: - Streak Tracking
    @Published public var streakCount: Int = 0
    @Published public var streakCompletedDates: Set<String> = [] // "YYYY-MM-DD"
    @Published public var lastStreakCompletionDate: String? = nil // "YYYY-MM-DD"
    @Published var activeStreakCelebration: StreakCelebration? = nil

    public init() {
        // Set default values first - ensure bg_app_light is the default
        appBackgroundAssetName = "bg_app_light"
        
        #if DEBUG
        // In debug builds, optionally reset app data on launch for fresh testing
        // Set environment variable RESET_APP_DATA=1 to enable auto-reset
        let shouldReset = ProcessInfo.processInfo.environment["RESET_APP_DATA"] == "1"
        if shouldReset {
            print("🔄 DEBUG: Auto-resetting app data on launch (RESET_APP_DATA=1)")
            LocalPersistence.resetAll()
            appBackgroundAssetName = "bg_app_light" // Reset to new default
        }
        #endif

        restoreFromDisk()
        
        // Non-premium: preferences can only be General. Ensure it's equipped.
        if !isPremium {
            selectedInterestTopicIDs = Self.generalTopicIDs
            persistToDisk()
            print("✅ AppState: Non-premium — preferences set to General only")
        } else if selectedInterestTopicIDs.isEmpty {
            selectedInterestTopicIDs = Self.generalTopicIDs
            persistToDisk()
            print("✅ AppState: Default equipped category set to General")
        }
        
        // Ensure bg_app_light is set if nothing was restored
        if appBackgroundAssetName.isEmpty || appBackgroundAssetName == "bg_clouds_light" {
            appBackgroundAssetName = "bg_app_light"
        }
        
        // Theme sync will be handled when widgets are re-implemented
    }
    
    // MARK: - Persistence
    
    /// Saves all current state to UserDefaults
    func persistToDisk() {
        // Onboarding & Personalization
        LocalPersistence.saveBool(hasCompletedOnboarding, key: LocalKeys.hasCompletedOnboarding)
        LocalPersistence.saveStringSet(selectedInterestTopicIDs, key: LocalKeys.selectedInterestTopicIDs)
        LocalPersistence.saveStringSet(previewedCategoryIDs, key: LocalKeys.previewedCategoryIDs)
        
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
        
        // Profile Background
        LocalPersistence.saveString(profileBackgroundAssetName ?? "", key: LocalKeys.profileBackgroundAssetName)
        
        // App Background (global)
        LocalPersistence.saveString(appBackgroundAssetName, key: LocalKeys.appBackgroundAssetName)
        
        // Premium Background
        LocalPersistence.saveString(premiumBackgroundAssetName ?? "", key: LocalKeys.premiumBackgroundAssetName)
        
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
        
        // New Pills (first-download only)
        LocalPersistence.saveStringSet(clickedNewPillIDs, key: LocalKeys.clickedNewPillIDs)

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
        
        if let interestIDs = LocalPersistence.loadStringSet(key: LocalKeys.selectedInterestTopicIDs), !interestIDs.isEmpty {
            selectedInterestTopicIDs = interestIDs
            print("✅ Restored selectedInterestTopicIDs: \(interestIDs.count) topics")
        } else {
            selectedInterestTopicIDs = Self.generalTopicIDs
            persistToDisk()
            print("✅ Default equipped category: General")
        }
        
        if let previewedIDs = LocalPersistence.loadStringSet(key: LocalKeys.previewedCategoryIDs) {
            previewedCategoryIDs = previewedIDs
            print("✅ Restored previewedCategoryIDs: \(previewedIDs.count) categories")
        } else {
            print("⚠️ No saved value for previewedCategoryIDs, using default: []")
        }

        if let clickedIDs = LocalPersistence.loadStringSet(key: LocalKeys.clickedNewPillIDs) {
            clickedNewPillIDs = clickedIDs
        }
        
        // Feed Filters
        selectedTopicID = LocalPersistence.loadString(key: LocalKeys.selectedTopicID)
        selectedSubtopicID = LocalPersistence.loadString(key: LocalKeys.selectedSubtopicID)
        if selectedTopicID != nil || selectedSubtopicID != nil {
            print("✅ Restored feed filters: topic=\(selectedTopicID ?? "nil"), subtopic=\(selectedSubtopicID ?? "nil")")
        }
        
        // Wallpaper & App Icon (non-premium users are restricted to free themes in setWallpaper and setPremiumFromSubscription)
        if let wallpaper = LocalPersistence.loadString(key: LocalKeys.selectedWallpaper), !wallpaper.isEmpty {
            selectedWallpaper = wallpaper
            print("✅ Restored selectedWallpaper: \(wallpaper)")
        } else {
            selectedWallpaper = WallpaperCatalog.defaultFreeAssetName
            print("⚠️ No saved value for selectedWallpaper, using default: \(WallpaperCatalog.defaultFreeAssetName)")
        }
        
        if let appIconName = LocalPersistence.loadString(key: LocalKeys.selectedAppIconName) {
            selectedAppIconName = appIconName.isEmpty ? nil : appIconName
            print("✅ Restored selectedAppIconName: \(selectedAppIconName ?? "nil")")
        }
        
        // Profile Background
        if let bgName = LocalPersistence.loadString(key: LocalKeys.profileBackgroundAssetName), !bgName.isEmpty {
            profileBackgroundAssetName = bgName
            print("✅ Restored profileBackgroundAssetName: \(bgName)")
        }
        
        // App Background (global) - default to bg_app_light if not set
        if let bgName = LocalPersistence.loadString(key: LocalKeys.appBackgroundAssetName), !bgName.isEmpty {
            appBackgroundAssetName = bgName
            print("✅ Restored appBackgroundAssetName: \(bgName)")
        } else {
            appBackgroundAssetName = "bg_app_light" // Default to single background
            print("✅ Using default appBackgroundAssetName: bg_app_light")
        }
        
        // Premium Background
        if let bgName = LocalPersistence.loadString(key: LocalKeys.premiumBackgroundAssetName), !bgName.isEmpty {
            premiumBackgroundAssetName = bgName
            print("✅ Restored premiumBackgroundAssetName: \(bgName)")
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
    /// Ensures non-premium users have a free wallpaper (Flower Sky). Call on app foreground / appear to enforce.
    public func enforceNonPremiumWallpaper() {
        guard !isPremium else { return }
        guard selectedWallpaper != WallpaperCatalog.defaultFreeAssetName else { return }
        selectedWallpaper = WallpaperCatalog.defaultFreeAssetName
        persistToDisk()
        objectWillChange.send()
    }
    
    /// Sets the wallpaper. Non-premium users can only use free themes (e.g. Flower Sky); premium users can change freely.
    public func setWallpaper(_ assetName: String) {
        if !isPremium && !WallpaperCatalog.isFreeWallpaper(assetName) {
            // Non-premium: reject premium wallpaper
            return
        }
        selectedWallpaper = assetName
        persistToDisk()
    }
    
    // MARK: - Theme Management
    
    /// Maps wallpaper asset name to GoatThemeID
    private func mapWallpaperToThemeID(_ assetName: String) -> GoatThemeID {
        // Map common wallpapers to themes
        if assetName.contains("abstract_blue") || assetName.contains("ocean") {
            return .oceanNight
        } else if assetName.contains("abstract_purple") || assetName.contains("lavender") {
            return .lavenderDream
        } else if assetName.contains("dark") || assetName.contains("midnight") || assetName.contains("charcoal") {
            return .charcoalDark
        } else if assetName.contains("mountain") || assetName.contains("nature") {
            return .forestGreen
        } else if assetName.contains("orange") || assetName.contains("coral") || assetName.contains("sunset") {
            return .sunsetCoral
        } else if assetName.contains("green") {
            return .forestGreen
        } else if assetName.contains("cream") || assetName.contains("cloud") {
            return .cloudCream
        } else {
            // Default to mintSky
            return .mintSky
        }
    }

    public func setFeedFilter(topicID: String?, subtopicID: String?) {
        selectedTopicID = topicID
        selectedSubtopicID = subtopicID
        persistToDisk()
    }
    
    // MARK: - Onboarding & Interest Management
    /// Completes onboarding and sets initial user interests. Non-premium: only General is stored.
    public func completeOnboarding(with interests: Set<String>) {
        if isPremium {
            selectedInterestTopicIDs = interests.isEmpty ? Self.generalTopicIDs : interests
        } else {
            selectedInterestTopicIDs = Self.generalTopicIDs
        }
        hasCompletedOnboarding = true
        persistToDisk()
    }
    
    /// Replaces the current set of interest topic IDs. Non-premium: only General is allowed; input is ignored.
    public func setInterests(_ interests: Set<String>) {
        if isPremium {
            selectedInterestTopicIDs = interests.isEmpty ? Self.generalTopicIDs : interests
        } else {
            selectedInterestTopicIDs = Self.generalTopicIDs
        }
        persistToDisk()
    }
    
    /// Updates interests by adding and/or removing topic IDs. Non-premium: no-op (stays General only).
    public func updateInterests(add: Set<String>, remove: Set<String>) {
        guard isPremium else {
            selectedInterestTopicIDs = Self.generalTopicIDs
            persistToDisk()
            return
        }
        selectedInterestTopicIDs.formUnion(add)
        selectedInterestTopicIDs.subtract(remove)
        persistToDisk()
    }
    
    /// Marks a category as previewed (for non-premium users)
    /// - Parameter categoryID: The topic ID of the category that was previewed
    public func markCategoryAsPreviewed(_ categoryID: String) {
        previewedCategoryIDs.insert(categoryID)
        persistToDisk()
        print("✅ Marked category '\(categoryID)' as previewed")
    }
    
    /// Checks if a category has been previewed
    /// - Parameter categoryID: The topic ID of the category to check
    /// - Returns: True if the category has been previewed, false otherwise
    public func hasPreviewedCategory(_ categoryID: String) -> Bool {
        return previewedCategoryIDs.contains(categoryID)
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
        
        // Sync to FactManager for widget sync
        syncLikesToFactManager()
    }
    
    /// Syncs AppState likes to FactManager and updates widget
    func syncLikesToFactManager() {
        let factManager = FactManager.shared
        
        // Update FactManager's likedFactIDs to match AppState exactly
        factManager.likedFactIDs = likedFactIDs
        
        // Save to FactManager's storage
        factManager.saveLikes()
        
        // Sync to widget immediately
        factManager.syncFactsToWidget()
        
        // Reload widget timelines
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
        
        print("✅ Synced \(likedFactIDs.count) liked facts to widget")
    }

    public func pushRecent(factID: String) {
        // de-dupe then push to front, cap at 50
        recentFactIDs.removeAll { $0 == factID }
        recentFactIDs.insert(factID, at: 0)
        if recentFactIDs.count > Self.recentFactsMaxCount {
            recentFactIDs.removeLast(recentFactIDs.count - Self.recentFactsMaxCount)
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
        objectWillChange.send()
        persistToDisk()
    }

    public func removeFactFromCollection(collectionID: UUID, factID: String) {
        guard let idx = collections.firstIndex(where: { $0.id == collectionID }) else { return }
        collections[idx].factIDs.removeAll { $0 == factID }
        objectWillChange.send()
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
        // Also remove from all collections
        for idx in collections.indices {
            collections[idx].factIDs.removeAll { $0 == id }
        }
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
    /// - Returns: StreakUpdateResult indicating if streak started, continued, or none
    @discardableResult
    func markTodayStreakCompleted() -> StreakUpdateResult {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let todayString = formatter.string(from: today)
        
        // Check if already completed today
        guard !streakCompletedDates.contains(todayString) else {
            return .none // Already completed today
        }
        
        // Calculate streak count before adding today
        let previousLastDate = lastStreakCompletionDate
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today) ?? today
        let wasFirstTime = previousLastDate == nil
        
        if let lastDateString = previousLastDate,
           let lastDate = formatter.date(from: lastDateString) {
            if calendar.isDate(lastDate, inSameDayAs: yesterday) {
                // Yesterday was completed, increment streak
                streakCount += 1
            } else if calendar.isDate(lastDate, inSameDayAs: today) {
                // Same day, don't increment (shouldn't happen due to guard)
                return .none
            } else {
                // Missed yesterday, reset to 1 (streak started)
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
        
        // Return result based on whether streak was started or continued
        if wasFirstTime || (previousLastDate != nil && !calendar.isDate(formatter.date(from: previousLastDate!) ?? today, inSameDayAs: yesterday)) {
            // Streak started (first time or after missing a day)
            return .started(newCount: streakCount)
        } else {
            // Streak continued
            return .continued(newCount: streakCount)
        }
    }
    
    /// Checks if a date string is in the completed dates set
    /// - Parameter dateString: Date string in "YYYY-MM-DD" format
    /// - Returns: True if the date is completed
    public func isDateCompleted(_ dateString: String) -> Bool {
        return streakCompletedDates.contains(dateString)
    }

    // MARK: - Data Management
    
    /// Clears all recent facts
    public func clearRecents() {
        recentFactIDs = []
        persistToDisk()
        print("✅ Cleared recent facts")
    }
    
    /// Clears all liked facts
    public func clearLikes() {
        likedFactIDs = []
        persistToDisk()
        print("✅ Cleared liked facts")
    }
    
    /// Resets all app data (onboarding, interests, likes, recents, collections, user facts)
    public func resetAll() {
        hasCompletedOnboarding = false
        selectedInterestTopicIDs = []
        likedFactIDs = []
        recentFactIDs = []
        collections = []
        userFacts = []
        persistToDisk()
        print("✅ Reset all app data")
    }

    // MARK: - New Pills
    /// Mark a home page "NEW" pill as clicked; it will never show again.
    public func markNewPillAsClicked(_ pillID: String) {
        guard !clickedNewPillIDs.contains(pillID) else { return }
        clickedNewPillIDs.insert(pillID)
        persistToDisk()
        objectWillChange.send()
    }

    // MARK: - Subscription (RevenueCat)
    /// Called by SubscriptionManager when RevenueCat entitlement status changes.
    /// When premium becomes false, preferences are reset to General only and wallpaper to Flower Sky.
    public func setPremiumFromSubscription(_ premium: Bool) {
        isPremium = premium
        if !premium {
            selectedInterestTopicIDs = Self.generalTopicIDs
            selectedWallpaper = WallpaperCatalog.defaultFreeAssetName
            persistToDisk()
            print("✅ AppState: Premium lapsed — wallpaper reset to Flower Sky, preferences reset to General only")
        }
        objectWillChange.send()
    }

    // MARK: - Compatibility helpers (used by existing UI)
    public func isLiked(id: String) -> Bool { likedFactIDs.contains(id) }
    public func toggleLike(id: String) { toggleLike(factID: id)     }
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

