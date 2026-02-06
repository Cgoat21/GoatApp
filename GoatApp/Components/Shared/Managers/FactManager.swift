//
//  FactManager.swift
//  GoatApp
//
//  Manages facts loading, favorites, and selection
//

import Foundation
import Combine

final class FactManager: ObservableObject {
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
        // Load from Supabase only
        Task {
            await loadFactsFromSupabase()
        }
    }
    
    /// Loads facts from Supabase (primary source)
    @MainActor
    private func loadFactsFromSupabase() async {
        do {
            let factRows = try await FactService.shared.fetchAllFacts()
            
            // Convert FactRow to Fact (active only). Drop facts with no category label.
            let categoryTrimmed: (String?) -> String = { raw in
                guard let s = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !s.isEmpty else { return "" }
                return s
            }
            facts = factRows
                .filter { $0.isActive != false }
                .map { row in
                    Fact(
                        id: row.id.uuidString,
                        text: row.text,
                        category: categoryTrimmed(row.category),
                        tags: row.tags ?? [],
                        source: row.source,
                        backgroundStyle: nil,
                        likeCount: nil,
                        userCreated: false,
                        subcategory: row.subcategory,
                        era: row.era,
                        region: row.region,
                        noveltyScore: row.noveltyScore,
                        difficulty: row.difficulty,
                        textHash: row.textHash,
                        rarityBase: row.rarityBase,
                        rarityCurrent: row.rarityCurrent,
                        addictivenessScore: row.addictivenessScore,
                        charCount: row.charCount,
                        wordCount: row.wordCount,
                        sourceId: row.sourceId?.uuidString,
                        currentVersion: row.currentVersion
                    )
                }
                .filter { !$0.category.isEmpty }
            
            print("✅ Loaded \(facts.count) facts from Supabase")
            // Sync after facts are loaded so liked facts can be matched
            syncFactsToWidget()
            
            // Notify that facts are loaded so likes can be synced
            NotificationCenter.default.post(name: .factsLoaded, object: nil)
        } catch {
            print("❌ Failed to load from Supabase: \(error.localizedDescription)")
            // Set empty array if Supabase fails - app will show empty state
            facts = []
            syncFactsToWidget()
            NotificationCenter.default.post(name: .factsLoaded, object: nil)
        }
    }
    
    /// Syncs facts to App Group for widget access
    func syncFactsToWidget() {
        // Save all facts
        let widgetFacts = facts.map { fact in
            WidgetFact(id: fact.id, text: fact.text, category: fact.category)
        }
        WidgetDataStore.shared.saveFacts(widgetFacts)
        
        // Set fact of the day (deterministic by date)
        if !facts.isEmpty {
            let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
            let factIndex = (dayOfYear - 1) % facts.count
            let factOfDay = facts[factIndex]
            let widgetFactOfDay = WidgetFact(id: factOfDay.id, text: factOfDay.text, category: factOfDay.category)
            WidgetDataStore.shared.saveFactOfDay(widgetFactOfDay)
        }
        
        // Sync liked facts to widget
        let likedFacts = facts.filter { likedFactIDs.contains($0.id) }
        let widgetLikedFacts = likedFacts.map { fact in
            WidgetFact(id: fact.id, text: fact.text, category: fact.category)
        }
        WidgetDataStore.shared.saveLikedFacts(widgetLikedFacts)
        
        print("📱 Widget Sync: \(facts.count) facts, \(likedFacts.count) liked facts")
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
        syncFactsToWidget() // Update liked facts in widget
    }

    func addUserCreatedFact(text: String, category: String, source: String?) {
        let new = Fact(
            id: UUID().uuidString,
            text: text,
            category: category,
            tags: [],
            source: source,
            backgroundStyle: nil,
            likeCount: 0,
            userCreated: true
        )
        createdFacts.insert(new, at: 0)
        facts.insert(new, at: 0)
        saveCreatedFacts()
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

    func saveLikes() {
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
    
}

