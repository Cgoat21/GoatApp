import Foundation
import Combine
import SwiftUI

final class FeedViewModel: ObservableObject {
    @Published var items: [FeedItem] = []
    @Published var currentIndex: Int = 0
    
    private var factManager: FactManager
    private var appState: AppState?
    private var cancellables = Set<AnyCancellable>()
    private var seenIDs: Set<String> = []
    
    /// Home deck and index saved when user switches to a category; restored when switching back to home.
    private var savedHomeDeck: (items: [FeedItem], currentIndex: Int)?
    /// Last selectedTopicID to detect home vs category transitions. nil = home.
    private var lastSelectedTopicID: String?
    private var hasReceivedFilterAtLeastOnce = false
    
    init(factManager: FactManager = .shared, appState: AppState? = nil) {
        self.factManager = factManager
        self.appState = appState
        
        // Observe FactManager's facts immediately - this will reload when Supabase facts load
        factManager.$facts
            .dropFirst() // Skip initial empty array
            .debounce(for: .milliseconds(100), scheduler: RunLoop.main) // Debounce rapid changes
            .sink { [weak self] facts in
                guard let self = self else { return }
                print("🔄 FeedViewModel: FactManager facts changed, now has \(facts.count) facts")
                // Try to load even if appState isn't set yet (it will be set in start/updateAppState)
                if self.appState != nil {
                    self.loadFacts()
                }
            }
            .store(in: &cancellables)
        
        // Also listen for factsLoaded notification (more immediate)
        NotificationCenter.default.publisher(for: .factsLoaded)
            .sink { [weak self] _ in
                guard let self = self else { return }
                print("🔄 FeedViewModel: Received .factsLoaded notification")
                // Try to load even if appState isn't set yet
                if self.appState != nil {
                    self.loadFacts(repo: FactRepository.shared)
                }
            }
            .store(in: &cancellables)
        
        // Load initial facts
        loadFacts()
        
        // Observe AppState changes if provided
        if let appState = appState {
            observeAppState(appState)
        }
    }
    
    var currentItem: FeedItem? {
        guard !items.isEmpty, currentIndex >= 0, currentIndex < items.count else { return nil }
        return items[currentIndex]
    }

    func next() {
        guard !items.isEmpty else { return }
        guard let appState = appState else {
            currentIndex = min(currentIndex + 1, items.count - 1)
            return
        }
        let isHome = (appState.selectedTopicID == nil)
        let isPremiumMultiTopic = isHome && appState.isPremium && appState.selectedInterestTopicIDs.count > 1
        
        if let current = currentItem {
            seenIDs.insert(current.id)
            if isHome {
                if isPremiumMultiTopic, let topicID = current.topicID {
                    var topicSeen = LocalPersistence.loadStringSet(key: LocalKeys.homeFeedSeenFactIDsPrefix + topicID) ?? Set<String>()
                    topicSeen.insert(current.id)
                    LocalPersistence.saveStringSet(topicSeen, key: LocalKeys.homeFeedSeenFactIDsPrefix + topicID)
                } else {
                    var homeSeen = LocalPersistence.loadStringSet(key: LocalKeys.homeFeedSeenFactIDs) ?? Set<String>()
                    homeSeen.insert(current.id)
                    LocalPersistence.saveStringSet(homeSeen, key: LocalKeys.homeFeedSeenFactIDs)
                }
            }
        }
        
        if currentIndex + 1 >= items.count {
            if isPremiumMultiTopic {
                loadFacts(repo: FactRepository.shared)
            } else {
                items.shuffle()
                currentIndex = 0
            }
        } else {
            currentIndex += 1
        }
    }
    
    func previous() {
        guard !items.isEmpty else { return }
        if currentIndex > 0 {
            currentIndex -= 1
        }
    }
    
    /// Sets the current fact by finding it in the items array
    /// If the fact is not in the current items, reloads facts and tries again
    /// - Parameter factID: The ID of the fact to set as current
    func setCurrent(factID: String) {
        // First try to find it in current items
        if let index = items.firstIndex(where: { $0.id == factID }) {
            currentIndex = index
            return
        }
        
        // If not found, reload facts (in case filtering changed) and try again
        loadFacts(repo: FactRepository.shared)
        if let index = items.firstIndex(where: { $0.id == factID }) {
            currentIndex = index
        }
    }
    
    /// Sets the current fact from a FactItem
    /// - Parameters:
    ///   - fact: The FactItem to set as current
    ///   - appState: Current app state
    func setCurrent(fact: FactItem, appState: AppState) {
        // Update appState reference if needed
        self.appState = appState
        
        // Push to recent
        appState.pushRecent(factID: fact.id)
        
        // Set as current
        setCurrent(factID: fact.id)
    }
    
    func refresh(appState: AppState, repo: FactRepository) {
        seenIDs.removeAll()
        self.appState = appState
        loadFacts(repo: repo)
        currentIndex = 0
    }
    
    func start(appState: AppState, repo: FactRepository) {
        // Initialize if currentItem is nil or items are empty
        guard currentItem == nil || items.isEmpty else { return }
        
        self.appState = appState
        loadFacts(repo: repo)
        
        if !items.isEmpty {
            currentIndex = 0
        }
    }
    
    func updateAppState(_ appState: AppState) {
        self.appState = appState
        observeAppState(appState)
        loadFacts()
    }
    
    private func observeAppState(_ appState: AppState) {
        // Listen for facts reload notification
        NotificationCenter.default.publisher(for: .reloadFacts)
            .sink { [weak self] _ in
                guard let self = self, self.appState != nil else { return }
                // Refresh facts when reload notification is received
                self.loadFacts(repo: FactRepository.shared)
            }
            .store(in: &cancellables)
        
        // Reload facts when filtering state changes; save/restore home deck on category switch
        Publishers.CombineLatest4(
            appState.$selectedTopicID,
            appState.$selectedSubtopicID,
            appState.$selectedInterestTopicIDs,
            appState.$userFacts
        )
        .debounce(for: .milliseconds(100), scheduler: RunLoop.main)
        .sink { [weak self] _, _, _, _ in
            guard let self = self, let appState = self.appState else { return }
            let nowTopic = appState.selectedTopicID
            let nowHome = (nowTopic == nil)
            
            if !self.hasReceivedFilterAtLeastOnce {
                self.hasReceivedFilterAtLeastOnce = true
                self.lastSelectedTopicID = nowTopic
                self.loadFacts(repo: FactRepository.shared)
                return
            }
            
            let wasHome = (self.lastSelectedTopicID == nil)
            
            if nowHome && !wasHome {
                // Switched to home: restore saved deck if we have it
                if let saved = self.savedHomeDeck {
                    self.items = saved.items
                    self.currentIndex = saved.currentIndex
                } else {
                    self.loadFacts(repo: FactRepository.shared)
                }
            } else if !nowHome && wasHome {
                // Switched to category: save home deck then load category
                if !self.items.isEmpty {
                    self.savedHomeDeck = (self.items, self.currentIndex)
                }
                self.loadFacts(repo: FactRepository.shared)
            } else {
                // Same kind (both home or both category) or different category
                self.loadFacts(repo: FactRepository.shared)
            }
            self.lastSelectedTopicID = nowTopic
        }
        .store(in: &cancellables)
    }
    
    private static let multiTopicMinDeckSize = 50
    
    private func loadFacts(repo: FactRepository = FactRepository.shared) {
        guard let appState = appState else {
            items = []
            currentIndex = 0
            return
        }
        
        print("📊 FeedViewModel: Loading facts. FactManager has \(factManager.facts.count) facts")
        
        let isHome = (appState.selectedTopicID == nil)
        let isPremiumMultiTopic = isHome && appState.isPremium && appState.selectedInterestTopicIDs.count > 1
        
        if isPremiumMultiTopic {
            loadFactsMultiTopic(repo: repo, appState: appState)
            return
        }
        
        // Get filtered facts from repository (single-topic or non-premium)
        let filteredFacts = repo.getHomeFeedFacts(
            facts: factManager.facts,
            appState: appState
        )
        
        print("📊 FeedViewModel: After filtering, have \(filteredFacts.count) facts")
        
        let factsToUse: [Fact]
        if isHome {
            var homeSeen = LocalPersistence.loadStringSet(key: LocalKeys.homeFeedSeenFactIDs) ?? Set<String>()
            let unseen = filteredFacts.filter { !homeSeen.contains($0.id) }
            if unseen.isEmpty {
                homeSeen.removeAll()
                LocalPersistence.saveStringSet(homeSeen, key: LocalKeys.homeFeedSeenFactIDs)
                factsToUse = filteredFacts
            } else {
                factsToUse = unseen
            }
        } else {
            factsToUse = filteredFacts
        }
        
        // Convert Fact to FeedItem; only include items with a displayable category (non-premium = General only from repo)
        let mapped = factsToUse.map { fact in
            let topic: Topic = mapCategoryToTopic(fact.category)
            let topicID = mapCategoryToTopicID(fact.category)
            return FeedItem(
                id: fact.id,
                text: fact.text,
                topic: topic,
                source: fact.source,
                topicID: topicID,
                category: fact.category
            )
        }
        // Remove any item without a category icon (topicID or category required)
        items = mapped.filter { item in
            let hasCategory = (item.topicID != nil) || (item.category != nil && !item.category!.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            if !hasCategory {
                print("⚠️ FeedViewModel: Excluding fact (no category): '\(item.text.prefix(40))...'")
            }
            return hasCategory
        }
        
        if items.isEmpty {
            if !factManager.facts.isEmpty {
                print("⚠️ FeedViewModel: Have \(factManager.facts.count) Supabase facts but filtering resulted in 0 items (General-only for non-premium)")
            }
        }
        
        items.shuffle()
        print("📊 FeedViewModel: Final items count: \(items.count)")
        if currentIndex >= items.count {
            currentIndex = 0
        }
    }
    
    /// Builds an interleaved deck for premium home feed with multiple interests: random topic, then random unseen fact per topic; per-topic exhaust-before-repeat.
    private func loadFactsMultiTopic(repo: FactRepository, appState: AppState) {
        let grouped = repo.getHomeFeedFactsGroupedByTopic(facts: factManager.facts, appState: appState)
        let topicIDs = Array(appState.selectedInterestTopicIDs)
        
        var topicSeen: [String: Set<String>] = [:]
        for topicID in topicIDs {
            let key = LocalKeys.homeFeedSeenFactIDsPrefix + topicID
            topicSeen[topicID] = LocalPersistence.loadStringSet(key: key) ?? Set<String>()
        }
        
        var deck: [Fact] = []
        var attemptsWithoutProgress = 0
        let maxAttempts = 1000
        
        while deck.count < Self.multiTopicMinDeckSize && attemptsWithoutProgress < maxAttempts {
            var topicsWithUnseen: [String] = []
            for topicID in topicIDs {
                guard let facts = grouped[topicID], !facts.isEmpty else { continue }
                let seen = topicSeen[topicID] ?? []
                let unseen = facts.filter { !seen.contains($0.id) }
                if !unseen.isEmpty {
                    topicsWithUnseen.append(topicID)
                }
            }
            
            if topicsWithUnseen.isEmpty {
                for topicID in topicIDs {
                    topicSeen[topicID] = []
                    LocalPersistence.saveStringSet([], key: LocalKeys.homeFeedSeenFactIDsPrefix + topicID)
                }
                attemptsWithoutProgress += 1
                continue
            }
            
            let chosenTopicID = topicsWithUnseen.randomElement()!
            let factsInTopic = grouped[chosenTopicID]!
            let seen = topicSeen[chosenTopicID] ?? []
            let unseen = factsInTopic.filter { !seen.contains($0.id) }
            guard let fact = unseen.randomElement() else {
                attemptsWithoutProgress += 1
                continue
            }
            
            deck.append(fact)
            topicSeen[chosenTopicID, default: []].insert(fact.id)
            LocalPersistence.saveStringSet(topicSeen[chosenTopicID]!, key: LocalKeys.homeFeedSeenFactIDsPrefix + chosenTopicID)
            attemptsWithoutProgress = 0
        }
        
        let mapped = deck.map { fact in
            let topic: Topic = mapCategoryToTopic(fact.category)
            let topicID = mapCategoryToTopicID(fact.category)
            return FeedItem(
                id: fact.id,
                text: fact.text,
                topic: topic,
                source: fact.source,
                topicID: topicID,
                category: fact.category
            )
        }
        items = mapped.filter { item in
            (item.topicID != nil) || (item.category != nil && !item.category!.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        
        print("📊 FeedViewModel: Multi-topic deck count: \(items.count)")
        if currentIndex >= items.count {
            currentIndex = 0
        }
    }
    
    private func mapCategoryToTopic(_ category: String) -> Topic {
        let normalized = category.lowercased()
        
        // Map to Topic enum (limited set from FeedModels)
        switch normalized {
        case "science", "math", "mathematics":
            return .science
        case "motivation", "inspiration":
            return .motivation
        case "money", "business", "finance":
            return .money
        case "health", "medicine":
            return .health
        case "productivity":
            return .productivity
        case "faith", "religion":
            return .faith
        default:
            return .funFacts
        }
    }
    
    private func mapCategoryToTopicID(_ category: String) -> String? {
        // Use DynamicCategoryManager exclusively
        return DynamicCategoryManager.shared.getTopicID(for: category)
    }
}
