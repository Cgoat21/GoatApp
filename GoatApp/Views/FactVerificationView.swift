//
//  FactVerificationView.swift
//  GoatApp
//
//  View for verifying imported facts
//

import SwiftUI

struct FactVerificationView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var factManager = FactManager.shared
    @State private var selectedCategory: String? = nil
    @State private var searchText = ""
    @State private var isLoading = false
    @State private var factCounts: [String: Int] = [:]
    @State private var showingCategoryDetails = false
    
    private var categories: [String] {
        Array(Set(factManager.facts.map { $0.category })).sorted()
    }
    
    private var filteredFacts: [Fact] {
        var facts = factManager.facts
        
        if let category = selectedCategory {
            facts = facts.filter { $0.category == category }
        }
        
        if !searchText.isEmpty {
            let lowercased = searchText.lowercased()
            facts = facts.filter { fact in
                fact.text.lowercased().contains(lowercased) ||
                fact.category.lowercased().contains(lowercased) ||
                (fact.subcategory?.lowercased().contains(lowercased) ?? false)
            }
        }
        
        return facts
    }
    
    var body: some View {
        ZStack {
            AppBackground()
                .allowsHitTesting(false)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Fact Verification")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(Theme.darkGreenHeading)
                        
                        Text("Verify imported facts from Supabase")
                            .font(.system(size: 16))
                            .foregroundColor(Theme.darkGreenBody)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    
                    // Stats Cards
                    HStack(spacing: 12) {
                        StatCard(
                            title: "Total Facts",
                            value: "\(factManager.facts.count)",
                            icon: "doc.text.fill",
                            color: .blue
                        )
                        
                        StatCard(
                            title: "Categories",
                            value: "\(categories.count)",
                            icon: "folder.fill",
                            color: .green
                        )
                    }
                    .padding(.horizontal, 16)
                    
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Search facts...", text: $searchText)
                            .textFieldStyle(.plain)
                            .autocorrectionDisabled()
                            .zIndex(100)
                    }
                    .padding(12)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    .padding(.horizontal, 16)
                    
                    // Category Filter
                    if !categories.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                CategoryFilterChip(
                                    title: "All",
                                    isSelected: selectedCategory == nil
                                ) {
                                    selectedCategory = nil
                                }
                                
                                ForEach(categories, id: \.self) { category in
                                    CategoryFilterChip(
                                        title: category,
                                        isSelected: selectedCategory == category
                                    ) {
                                        selectedCategory = category
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    
                    // Facts List
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Facts (\(filteredFacts.count))")
                            .font(.system(size: 20, weight: .bold))
                            .padding(.horizontal, 16)
                        
                        if filteredFacts.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "doc.text.magnifyingglass")
                                    .font(.system(size: 48))
                                    .foregroundColor(.secondary.opacity(0.5))
                                
                                Text("No facts found")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.secondary)
                                
                                if factManager.facts.isEmpty {
                                    Text("Facts will appear here after import")
                                        .font(.system(size: 14))
                                        .foregroundColor(.secondary.opacity(0.7))
                                } else {
                                    Text("Try a different search or category")
                                        .font(.system(size: 14))
                                        .foregroundColor(.secondary.opacity(0.7))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else {
                            ForEach(filteredFacts.prefix(50)) { fact in
                                FactRowView(fact: fact)
                            }
                            .padding(.horizontal, 16)
                            
                            if filteredFacts.count > 50 {
                                Text("Showing first 50 of \(filteredFacts.count) facts")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 16)
                                    .padding(.top, 8)
                            }
                        }
                    }
                    
                    Spacer(minLength: 24)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    Task {
                        await refreshFacts()
                    }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
            }
        }
        .onAppear {
            Task {
                await refreshFacts()
            }
        }
    }
    
    private func refreshFacts() async {
        isLoading = true
        factManager.loadFacts()
        
        // Wait a bit for facts to load
        try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        
        // Count facts by category
        var counts: [String: Int] = [:]
        for fact in factManager.facts {
            counts[fact.category, default: 0] += 1
        }
        factCounts = counts
        
        isLoading = false
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
                Spacer()
            }
            
            Text(value)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Theme.darkGreenHeading)
            
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(Theme.darkGreenBody)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Theme.whiteButtonBackground)
        )
    }
}

// MARK: - Category Filter Chip

struct CategoryFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : Theme.buttonTextDark)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? Theme.darkGreenIcon : Theme.whiteButtonBackground)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Fact Row View

struct FactRowView: View {
    let fact: Fact
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(fact.text)
                .font(.system(size: 15))
                .foregroundColor(Theme.darkGreenHeading)
                .lineLimit(3)
            
            HStack {
                Label(fact.category, systemImage: "folder.fill")
                    .font(.system(size: 12))
                    .foregroundColor(Theme.darkGreenBody)
                
                if let subcategory = fact.subcategory {
                    Text("•")
                        .foregroundColor(Theme.darkGreenBody)
                    Text(subcategory)
                        .font(.system(size: 12))
                        .foregroundColor(Theme.darkGreenBody)
                }
                
                Spacer()
                
                if let noveltyScore = fact.noveltyScore {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                        Text("\(noveltyScore)")
                            .font(.system(size: 12))
                    }
                    .foregroundColor(noveltyScore >= 70 ? .green : .orange)
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Theme.whiteButtonBackground)
        )
    }
}

#Preview {
    NavigationStack {
        FactVerificationView()
            .environmentObject(Router())
    }
}

