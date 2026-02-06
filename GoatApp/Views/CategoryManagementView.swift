//
//  CategoryManagementView.swift
//  GoatApp
//
//  View for managing and viewing all fact categories
//

import SwiftUI
import Foundation

struct CategoryManagementView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var categoryManager = DynamicCategoryManager.shared
    @State private var searchText = ""
    @State private var selectedCategory: DynamicCategory?
    @State private var showingBulkImport = false
    
    private var filteredCategories: [DynamicCategory] {
        if searchText.isEmpty {
            return categoryManager.categories
        }
        return categoryManager.categories.filter { category in
            category.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        ZStack {
            AppBackground()
                .allowsHitTesting(false)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Category Management")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(Theme.darkGreenHeading)
                        
                        Text("\(categoryManager.categories.count) categories with \(categoryManager.categories.reduce(0) { $0 + $1.factCount }) facts")
                            .font(.system(size: 16))
                            .foregroundColor(Theme.darkGreenBody)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    
                    // Action Buttons
                    HStack(spacing: 12) {
                        Button(action: {
                            showingBulkImport = true
                        }) {
                            HStack {
                                Image(systemName: "square.and.arrow.down")
                                    .font(.system(size: 16, weight: .semibold))
                                Text("Import")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(
                                    colors: [Color.blue, Color.purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                        }
                        
                        Button(action: {
                            router.push(.factVerification)
                        }) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 16, weight: .semibold))
                                Text("Verify")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                    Color.green
                            )
                            .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Search categories...", text: $searchText)
                            .textFieldStyle(.plain)
                            .autocorrectionDisabled()
                    }
                    .padding(12)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    .padding(.horizontal, 16)
                    .zIndex(100)
                    
                    // All Categories
                    VStack(alignment: .leading, spacing: 12) {
                        Text(searchText.isEmpty ? "All Categories (\(filteredCategories.count))" : "Search Results (\(filteredCategories.count))")
                            .font(.system(size: 20, weight: .bold))
                            .padding(.horizontal, 16)
                        
                        if categoryManager.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else if filteredCategories.isEmpty {
                            Text("No categories found")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else {
                            LazyVGrid(
                                columns: [
                                    GridItem(.flexible(), spacing: 12),
                                    GridItem(.flexible(), spacing: 12)
                                ],
                                spacing: 12
                            ) {
                                ForEach(filteredCategories) { category in
                                    CategoryCard(category: category) {
                                        selectedCategory = category
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    
                    Spacer(minLength: 24)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await categoryManager.loadCategories()
        }
        .sheet(isPresented: $showingBulkImport) {
            BulkImportView()
                .environmentObject(router)
        }
        .sheet(item: $selectedCategory) { category in
            CategoryDetailView(category: category)
        }
    }
    
}

// MARK: - Category Card

struct CategoryCard: View {
    let category: DynamicCategory
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Text(category.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
                
                Text("\(category.factCount) facts")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Category Detail View

struct CategoryDetailView: View {
    let category: DynamicCategory
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Category Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text(category.name)
                            .font(.system(size: 28, weight: .bold))
                        
                        Text("\(category.factCount) facts")
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    
                    // View Facts Button
                    Button(action: {
                        appState.setFeedFilter(topicID: category.topicID, subtopicID: nil)
                        dismiss()
                        router.popToRoot()
                    }) {
                        HStack {
                            Image(systemName: "eye.fill")
                            Text("View Facts in This Category")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(
                                colors: [Color.blue, Color.purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    
                    Spacer(minLength: 24)
                }
            }
            .navigationTitle("Category Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Bulk Import View

struct BulkImportView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var router: Router
    @State private var importText = ""
    @State private var selectedCategory: FactCategory = .science
    @State private var showingSuccess = false
    @State private var showingError = false
    @State private var errorMessage = ""
    @State private var importCount = 0
    @State private var isImporting = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Category") {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(FactCategory.allCases, id: \.self) { category in
                            Text(category.displayName).tag(category)
                        }
                    }
                }
                
                Section("Import Facts") {
                    ZStack(alignment: .topLeading) {
                        if importText.isEmpty {
                            Text("Paste facts here, one per paragraph (separated by blank lines)")
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 8)
                                .allowsHitTesting(false)
                        }
                        
                        TextEditor(text: $importText)
                            .frame(minHeight: 300)
                            .scrollContentBackground(.hidden)
                            .background(Color(.systemBackground))
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.sentences)
                    }
                    
                    Text("Enter facts, one per paragraph (separated by blank lines). Each fact can be multiple sentences.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if !importText.isEmpty {
                        let paragraphCount = importText
                            .components(separatedBy: "\n\n")
                            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
                            .count
                        
                        Text("\(paragraphCount) fact\(paragraphCount == 1 ? "" : "s") detected")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                
                Section {
                    Button {
                        importFacts()
                    } label: {
                        HStack {
                            if isImporting {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle())
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: "square.and.arrow.down")
                            }
                            Text(isImporting ? "Importing..." : "Import Facts")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .disabled(importText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isImporting)
                }
                
                if importCount > 0 {
                    Section {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Successfully imported \(importCount) fact\(importCount == 1 ? "" : "s")")
                                .foregroundColor(.green)
                        }
                    }
                }
            }
            .navigationTitle("Bulk Import")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("Import Complete", isPresented: $showingSuccess) {
                Button("OK") {
                    importText = ""
                    importCount = 0
                }
            } message: {
                Text("Successfully imported \(importCount) fact\(importCount == 1 ? "" : "s") into \(selectedCategory.displayName)")
            }
            .alert("Import Failed", isPresented: $showingError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private func importFacts() {
        guard !isImporting else { return }
        
        isImporting = true
        importCount = 0
        
        Task {
            do {
                // Split by paragraphs (double newlines or blank lines)
                // Also handle single newlines if there are no double newlines
                let paragraphs: [String]
                
                if importText.contains("\n\n") {
                    // Split by double newlines
                    paragraphs = importText
                        .components(separatedBy: "\n\n")
                        .map { paragraph in
                            // Clean up: remove single newlines within paragraph, trim whitespace
                            paragraph
                                .components(separatedBy: .newlines)
                                .map { $0.trimmingCharacters(in: .whitespaces) }
                                .filter { !$0.isEmpty }
                                .joined(separator: " ")
                                .trimmingCharacters(in: .whitespacesAndNewlines)
                        }
                        .filter { !$0.isEmpty }
                } else {
                    // Fallback: split by single newlines if no double newlines found
                    paragraphs = importText
                        .components(separatedBy: .newlines)
                        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                        .filter { !$0.isEmpty }
                }
                
                guard !paragraphs.isEmpty else {
                    await MainActor.run {
                        isImporting = false
                        errorMessage = "No facts found. Make sure to separate facts with blank lines."
                        showingError = true
                    }
                    return
                }
                
                print("📝 Parsed \(paragraphs.count) facts from input")
                
                // Convert to BulkFactInput
                let facts = paragraphs.map { text in
                    BulkFactInput(
                        text: text,
                        category: selectedCategory.displayName,
                        isActive: true,
                        reviewStatus: "approved"
                    )
                }
                
                print("🔄 Importing \(facts.count) facts to Supabase...")
                
                // Import in batches to avoid overwhelming the server
                let batchSize = 50
                var totalImported = 0
                
                for i in stride(from: 0, to: facts.count, by: batchSize) {
                    let endIndex = min(i + batchSize, facts.count)
                    let batch = Array(facts[i..<endIndex])
                    
                    let imported = try await FactService.shared.bulkInsertFacts(batch)
                    totalImported += imported
                    
                    print("✅ Imported batch \(i/batchSize + 1): \(imported) facts")
                }
                
                await MainActor.run {
                    importCount = totalImported
                    isImporting = false
                    showingSuccess = true
                    print("✅ Total imported: \(totalImported) facts")
                }
            } catch {
                print("❌ Failed to import facts: \(error)")
                await MainActor.run {
                    isImporting = false
                    errorMessage = "Failed to import facts: \(error.localizedDescription)\n\nMake sure you're connected to Supabase and the facts table exists."
                    showingError = true
                }
            }
        }
    }
}

// Make FactCategory Identifiable for sheet
extension FactCategory: Identifiable {
    public var id: String { rawValue }
}

#Preview {
    NavigationStack {
        CategoryManagementView()
            .environmentObject(Router())
    }
}

