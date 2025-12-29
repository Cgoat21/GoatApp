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
    
    init(factManager: FactManager = .shared, appState: AppState? = nil) {
        self.factManager = factManager
        self.appState = appState
        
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
        if let current = currentItem {
            seenIDs.insert(current.id)
        }
        currentIndex = (currentIndex + 1) % items.count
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
        // Clear seen IDs
        seenIDs.removeAll()
        
        // Update appState reference
        self.appState = appState
        
        // Reload facts with new filtering
        loadFacts(repo: repo)
        
        // Pick a new current fact (reset to first item or random if available)
        if !items.isEmpty {
            // Try to find an unseen fact
            if let unseenItem = items.first(where: { !seenIDs.contains($0.id) }) {
                if let index = items.firstIndex(where: { $0.id == unseenItem.id }) {
                    currentIndex = index
                } else {
                    currentIndex = 0
                }
            } else {
                // All facts seen, reset and start from beginning
                currentIndex = 0
            }
        } else {
            currentIndex = 0
        }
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
        NotificationCenter.default.publisher(for: NSNotification.Name("ReloadFacts"))
            .sink { [weak self] _ in
                guard let self = self, self.appState != nil else { return }
                // Refresh facts when reload notification is received
                self.loadFacts(repo: FactRepository.shared)
            }
            .store(in: &cancellables)
        // Reload facts when filtering state changes
        Publishers.CombineLatest4(
            appState.$selectedTopicID,
            appState.$selectedSubtopicID,
            appState.$selectedInterestTopicIDs,
            appState.$userFacts
        )
        .debounce(for: .milliseconds(100), scheduler: RunLoop.main)
        .sink { [weak self] _ in
            self?.loadFacts()
        }
        .store(in: &cancellables)
    }
    
    private func loadFacts(repo: FactRepository = FactRepository.shared) {
        guard let appState = appState else {
            // Fallback to sample data if no appState
            items = FeedSamples.all
            currentIndex = 0
            return
        }
        
        // Get filtered facts from repository
        let filteredFacts = repo.getHomeFeedFacts(
            facts: factManager.facts,
            appState: appState
        )
        
        // Convert Fact to FeedItem
        items = filteredFacts.map { fact in
            // Map category to Topic enum (fallback to funFacts if not found)
            let topic: Topic = mapCategoryToTopic(fact.category)
            // Get topicID from category for debugging
            let topicID = mapCategoryToTopicID(fact.category)
            
            return FeedItem(
                id: fact.id,
                text: fact.text,
                topic: topic,
                author: fact.author,
                source: fact.source,
                topicID: topicID
            )
        }
        
        // If no filtered facts, use samples as fallback
        if items.isEmpty {
            items = FeedSamples.all
        }
        
        // Reset index if current index is out of bounds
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
        let normalized = category.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Map common category names to topic IDs (matching FactRepository logic)
        let categoryMap: [String: String] = [
            "animals": "animals", "animal": "animals",
            "science": "science", "math": "science", "mathematics": "science",
            "space": "space",
            "technology": "technology", "tech": "technology",
            "human body": "human-body", "humanbody": "human-body", "body": "human-body",
            "psychology": "psychology", "mind": "psychology",
            "ocean": "ocean", "sea": "ocean",
            "dinosaurs": "dinosaurs", "dinosaur": "dinosaurs",
            "nature": "nature",
            "weather": "weather",
            "history": "history",
            "ancient civilizations": "ancient-civilizations", "ancient": "ancient-civilizations",
            "geography": "geography",
            "countries": "countries-cultures", "cultures": "countries-cultures",
            "money": "money", "finance": "money",
            "business": "business",
            "economics": "economics",
            "cars": "cars", "car": "cars",
            "aviation": "aviation",
            "sports": "sports",
            "food": "food",
            "art": "art-design", "design": "art-design",
            "music": "music",
            "movies": "movies", "film": "movies",
            "religion": "religion-belief", "belief": "religion-belief", "faith": "religion-belief",
            "philosophy": "philosophy",
            "weird": "weird-facts", "weird facts": "weird-facts",
            "did you know": "did-you-know", "didyouknow": "did-you-know",
            "general": "did-you-know", "trivia": "did-you-know"
        ]
        
        // Direct match
        if let topicID = categoryMap[normalized] {
            return topicID
        }
        
        // Partial match
        for (key, topicID) in categoryMap {
            if normalized.contains(key) || key.contains(normalized) {
                return topicID
            }
        }
        
        // Default
        return "did-you-know"
    }
}
