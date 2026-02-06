import SwiftUI

struct FactEditorView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    @StateObject private var categoryManager = DynamicCategoryManager.shared
    
    let factID: String? // nil for new fact, non-nil for editing
    
    @State private var text: String = ""
    @State private var selectedTopicID: String = ""
    @State private var selectedSubtopicID: String? = nil
    @State private var showError = false
    @State private var errorMessage = ""
    
    private var isEditing: Bool {
        factID != nil
    }
    
    // Get available categories from DynamicCategoryManager
    private var availableCategories: [DynamicCategory] {
        categoryManager.categories
            .filter { $0.factCount >= 5 } // Filter by minimum 5 facts
            .sorted { $0.name < $1.name } // Sort alphabetically
    }
    
    private var selectedCategory: DynamicCategory? {
        availableCategories.first(where: { $0.topicID == selectedTopicID })
    }
    
    private var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !selectedTopicID.isEmpty
    }
    
    var body: some View {
        Form {
            Section {
                TextEditor(text: $text)
                    .frame(minHeight: 120)
                    .scrollContentBackground(.hidden)
                    .background(Color(.systemBackground))
                    .onAppear {
                        if isEditing, let fact = appState.userFacts.first(where: { $0.id == factID }) {
                            text = fact.text
                            selectedTopicID = fact.topicID
                            selectedSubtopicID = fact.subtopicID
                        }
                    }
            } header: {
                Text("Fact Text")
            } footer: {
                Text("Enter the fact or quote you want to save.")
            }
            
            Section {
                Picker("Category", selection: $selectedTopicID) {
                    Text("Select a category")
                        .tag("")
                    ForEach(availableCategories) { category in
                        HStack {
                            CategoryBadge(
                                categoryName: category.name,
                                topicID: category.topicID
                            )
                            .scaleEffect(0.8)
                            Text(category.name)
                        }
                        .tag(category.topicID)
                    }
                }
            } header: {
                Text("Category")
            } footer: {
                Text("Choose the category for this fact. Categories are loaded from Supabase.")
            }
        }
        .navigationTitle(isEditing ? "Edit Fact" : "New Fact")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    router.pop()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    saveFact()
                }
                .disabled(!canSave)
            }
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }
    
    private func saveFact() {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedText.isEmpty else {
            errorMessage = "Fact text cannot be empty."
            showError = true
            return
        }
        
        guard !selectedTopicID.isEmpty else {
            errorMessage = "Please select a topic."
            showError = true
            return
        }
        
        if isEditing, let id = factID {
            appState.updateUserFact(id: id, newText: trimmedText, topicID: selectedTopicID, subtopicID: selectedSubtopicID)
        } else {
            appState.addUserFact(text: trimmedText, topicID: selectedTopicID, subtopicID: selectedSubtopicID)
        }
        
        router.pop()
    }
}

#Preview {
    NavigationStack {
        FactEditorView(factID: nil)
            .environmentObject(AppState())
            .environmentObject(Router())
    }
}

