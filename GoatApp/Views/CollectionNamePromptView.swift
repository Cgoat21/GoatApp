import SwiftUI

struct CollectionNamePromptView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var supabase: SupabaseService
    
    let collectionID: UUID? // nil for create, non-nil for rename
    @State private var name: String = ""
    @State private var showError = false
    
    private var isRenaming: Bool {
        collectionID != nil
    }
    
    private var currentName: String {
        if let id = collectionID,
           let collection = appState.collections.first(where: { $0.id == id }) {
            return collection.name
        }
        return ""
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Collection name", text: $name)
                        .autocapitalization(.words)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled(false)
                        .onAppear {
                            if isRenaming {
                                name = currentName
                            }
                        }
                } header: {
                    Text(isRenaming ? "Rename Collection" : "New Collection")
                } footer: {
                    Text("Enter a name for your collection.")
                }
            }
            .navigationTitle(isRenaming ? "Rename" : "New Collection")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Collection name cannot be empty.")
            }
        }
    }
    
    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            showError = true
            return
        }
        
        if let id = collectionID {
            appState.renameCollection(id: id, name: trimmedName)
        } else {
            let wasFirstCollection = appState.collections.isEmpty
            appState.createCollection(name: trimmedName)
            // Check if this was the first collection and trigger banner if not signed in
            if wasFirstCollection && appState.collections.count == 1 && supabase.sessionUserID == nil {
                appState.triggerSyncBannerIfEligible()
            }
        }
        
        dismiss()
    }
}

#Preview {
    CollectionNamePromptView(collectionID: nil)
        .environmentObject(AppState())
}

