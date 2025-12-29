import SwiftUI

struct FactEditorView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    
    let factID: String? // nil for new fact, non-nil for editing
    
    @State private var text: String = ""
    @State private var selectedTopicID: String = ""
    @State private var selectedSubtopicID: String? = nil
    @State private var showError = false
    @State private var errorMessage = ""
    
    private var isEditing: Bool {
        factID != nil
    }
    
    private var selectedTopic: TopicsCatalog.Topic? {
        TopicsCatalog.topic(withID: selectedTopicID)
    }
    
    private var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !selectedTopicID.isEmpty
    }
    
    var body: some View {
        Form {
            Section {
                TextEditor(text: $text)
                    .frame(minHeight: 120)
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
                Picker("Topic", selection: $selectedTopicID) {
                    Text("Select a topic")
                        .tag("")
                    ForEach(TopicsCatalog.all) { topic in
                        HStack {
                            Image(systemName: topic.icon)
                            Text(topic.title)
                        }
                        .tag(topic.id)
                    }
                }
                .onChange(of: selectedTopicID) { _, newValue in
                    // Reset subtopic when topic changes
                    if let topic = TopicsCatalog.topic(withID: newValue),
                       let currentSubtopic = selectedSubtopicID,
                       !topic.subtopics.contains(where: { $0.id == currentSubtopic }) {
                        selectedSubtopicID = nil
                    }
                }
            } header: {
                Text("Topic")
            } footer: {
                Text("Choose the topic category for this fact.")
            }
            
            if let topic = selectedTopic, !topic.subtopics.isEmpty {
                Section {
                    Picker("Subtopic", selection: Binding(
                        get: { selectedSubtopicID ?? "" },
                        set: { selectedSubtopicID = $0.isEmpty ? nil : $0 }
                    )) {
                        Text("None")
                            .tag("")
                        ForEach(topic.subtopics) { subtopic in
                            Text(subtopic.title)
                                .tag(subtopic.id)
                        }
                    }
                } header: {
                    Text("Subtopic")
                } footer: {
                    Text("Optionally choose a more specific subtopic.")
                }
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

