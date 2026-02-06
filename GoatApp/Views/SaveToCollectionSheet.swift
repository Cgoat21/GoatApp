import SwiftUI

struct SaveToCollectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var supabase: SupabaseService
    
    let factID: String
    @State private var showCreateSheet = false
    @State private var newCollectionName: String = ""
    
    var body: some View {
        NavigationStack {
            List {
                // Inline "New Collection" section at the top
                Section {
                    HStack(spacing: 12) {
                        TextField("New collection name", text: $newCollectionName)
                            .textFieldStyle(.roundedBorder)
                            .autocapitalization(.words)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled(false)
                        
                        Button {
                            createAndSaveToNewCollection()
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(Theme.forestGreen)
                        }
                        .disabled(newCollectionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                } header: {
                    Text("Create New Collection")
                } footer: {
                    Text("Create a new collection and save this fact to it.")
                }
                
                if appState.collections.isEmpty {
                    Section {
                        VStack(spacing: 16) {
                            Image(systemName: "folder.badge.plus")
                                .font(.system(size: 48))
                                .foregroundStyle(.secondary)
                            Text("No collections yet")
                                .font(.headline)
                                .foregroundStyle(.primary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                    }
                }
                
                if !appState.collections.isEmpty {
                    Section("Existing Collections") {
                        ForEach(appState.collections) { collection in
                            CollectionToggleRow(
                                collection: collection,
                                factID: factID,
                                isInCollection: appState.isFact(factID, in: collection.id)
                            )
                            .onTapGesture {
                                toggleCollection(collectionID: collection.id)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Save to Collection")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(Theme.forestGreen)
                }
            }
            .sheet(isPresented: $showCreateSheet) {
                CollectionNamePromptView(collectionID: nil)
                    .environmentObject(appState)
            }
        }
    }
    
    private func createAndSaveToNewCollection() {
        let trimmedName = newCollectionName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        let wasFirstCollection = appState.collections.isEmpty
        // Create the collection
        appState.createCollection(name: trimmedName)
        
        // Find the newly created collection and add the fact to it
        if let newCollection = appState.collections.first(where: { $0.name == trimmedName }) {
            appState.addFactToCollection(collectionID: newCollection.id, factID: factID)
        }
        
        // Check if this was the first collection and trigger banner if not signed in
        if wasFirstCollection && appState.collections.count == 1 && supabase.sessionUserID == nil {
            appState.triggerSyncBannerIfEligible()
        }
        
        // Clear the text field
        newCollectionName = ""
        
        // Dismiss sheet so user sees home feed again (fact is now saved)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            dismiss()
        }
    }
    
    private func toggleCollection(collectionID: UUID) {
        if appState.isFact(factID, in: collectionID) {
            appState.removeFactFromCollection(collectionID: collectionID, factID: factID)
        } else {
            appState.addFactToCollection(collectionID: collectionID, factID: factID)
        }
        // Stay in sheet so user can add/remove from more collections; tap Done to close
    }
}

private struct CollectionToggleRow: View {
    let collection: FactCollection
    let factID: String
    let isInCollection: Bool
    
    var body: some View {
        HStack {
            Image(systemName: "folder.fill")
                .foregroundStyle(Theme.forestGreen)
                .font(.title3)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(collection.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Text("\(collection.factIDs.count) \(collection.factIDs.count == 1 ? "fact" : "facts")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if isInCollection {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Theme.forestGreen)
                    .font(.title3)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    SaveToCollectionSheet(factID: "test-id")
        .environmentObject(AppState())
        .environmentObject(Router())
}

