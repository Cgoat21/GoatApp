//
//  FactManager.swift
//  GoatApp
//
//  Manages facts loading, favorites, and selection
//

import Foundation
import Combine

class FactManager: ObservableObject {
    static let shared = FactManager()
    
    @Published var facts: [Fact] = []
    @Published var likedFactIDs: Set<String> = []
    @Published var createdFacts: [Fact] = []
    private var favorites: Set<String> = []
    
    private let appGroupIdentifier = "group.com.carson.goatapp"
    private let favoritesKey = "favorite_facts"
    private let likesKey = "liked_facts"
    private let createdFactsKey = "created_facts"
    
    private init() {
        loadFavorites()
        loadLikes()
        loadCreatedFacts()
    }
    
    func loadFacts() {
        guard let url = Bundle.main.url(forResource: "facts", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([Fact].self, from: data) else {
            facts = sampleFacts
            saveFactsToShared()
            return
        }
        facts = decoded
        saveFactsToShared()
    }
    
    func isFavorite(_ fact: Fact) -> Bool {
        favorites.contains(fact.id)
    }
    
    func toggleFavorite(_ fact: Fact) {
        if favorites.contains(fact.id) {
            favorites.remove(fact.id)
        } else {
            favorites.insert(fact.id)
        }
        saveFavorites()
    }
    
    func isLiked(_ fact: Fact) -> Bool {
        likedFactIDs.contains(fact.id)
    }

    func toggleLike(_ fact: Fact) {
        if likedFactIDs.contains(fact.id) {
            likedFactIDs.remove(fact.id)
            adjustLikeCount(for: fact.id, delta: -1)
        } else {
            likedFactIDs.insert(fact.id)
            adjustLikeCount(for: fact.id, delta: 1)
        }
        saveLikes()
        saveFactsToShared()
    }

    func addUserCreatedFact(text: String, category: String, author: String?, source: String?) {
        let new = Fact(
            id: UUID().uuidString,
            text: text,
            category: category,
            tags: [],
            author: author,
            source: source,
            backgroundStyle: nil,
            likeCount: 0,
            userCreated: true
        )
        createdFacts.insert(new, at: 0)
        facts.insert(new, at: 0)
        saveCreatedFacts()
        saveFactsToShared()
    }
    
    func getNextFacts(count: Int, mode: FactMode) -> [Fact] {
        let availableFacts: [Fact]
        
        switch mode {
        case .random:
            availableFacts = facts
        case .favoritesOnly:
            availableFacts = facts.filter { favorites.contains($0.id) }
        case .mixed:
            let favoriteFacts = facts.filter { favorites.contains($0.id) }
            let randomFacts = facts.filter { !favorites.contains($0.id) }
            if !favoriteFacts.isEmpty && Double.random(in: 0...1) < 0.7 {
                availableFacts = favoriteFacts
            } else {
                availableFacts = randomFacts.isEmpty ? facts : randomFacts
            }
        }
        
        guard !availableFacts.isEmpty else { return facts.prefix(count).map { $0 } }
        
        var selected: [Fact] = []
        var remaining = availableFacts.shuffled()
        
        for _ in 0..<min(count, availableFacts.count) {
            if let fact = remaining.popLast() {
                selected.append(fact)
            }
        }
        
        return selected
    }
    
    private func loadFavorites() {
        guard let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier),
              let data = sharedDefaults.data(forKey: favoritesKey),
              let decoded = try? JSONDecoder().decode(Set<String>.self, from: data) else {
            favorites = []
            return
        }
        favorites = decoded
    }
    
    private func saveFavorites() {
        guard let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier),
              let data = try? JSONEncoder().encode(favorites) else {
            return
        }
        sharedDefaults.set(data, forKey: favoritesKey)
    }
    
    private func saveFactsToShared() {
        guard let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier),
              let data = try? JSONEncoder().encode(facts) else {
            return
        }
        sharedDefaults.set(data, forKey: "all_facts")
    }
    
    private func adjustLikeCount(for id: String, delta: Int) {
        if let idx = facts.firstIndex(where: { $0.id == id }) {
            var updated = facts[idx]
            updated.likeCount = max(0, (updated.likeCount ?? 0) + delta)
            facts[idx] = updated
        }
    }

    private func loadLikes() {
        guard let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier),
              let data = sharedDefaults.data(forKey: likesKey),
              let decoded = try? JSONDecoder().decode(Set<String>.self, from: data) else {
            likedFactIDs = []
            return
        }
        likedFactIDs = decoded
    }

    private func saveLikes() {
        guard let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier),
              let data = try? JSONEncoder().encode(likedFactIDs) else {
            return
        }
        sharedDefaults.set(data, forKey: likesKey)
    }

    private func loadCreatedFacts() {
        guard let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier),
              let data = sharedDefaults.data(forKey: createdFactsKey),
              let decoded = try? JSONDecoder().decode([Fact].self, from: data) else {
            createdFacts = []
            return
        }
        createdFacts = decoded
        // Merge created facts into main facts if not present
        for created in createdFacts {
            if !facts.contains(where: { $0.id == created.id }) {
                facts.insert(created, at: 0)
            }
        }
    }

    private func saveCreatedFacts() {
        guard let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier),
              let data = try? JSONEncoder().encode(createdFacts) else {
            return
        }
        sharedDefaults.set(data, forKey: createdFactsKey)
    }
    
    // Sample facts as fallback
    private var sampleFacts: [Fact] {
        [
            Fact(id: "1", text: "Octopuses have three hearts and blue blood.", category: "Animals", tags: ["ocean", "biology"]),
            Fact(id: "2", text: "Honey never spoils. Archaeologists have found 3000-year-old honey that's still edible.", category: "Food", tags: ["history", "science"]),
            Fact(id: "3", text: "A day on Venus is longer than its year.", category: "Space", tags: ["astronomy", "planets"]),
        ]
    }
}

