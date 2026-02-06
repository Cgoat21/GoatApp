import SwiftUI

struct CollectionsView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var supabase: SupabaseService
    @StateObject private var factManager = FactManager.shared
    
    @State private var collectionToDelete: FactCollection? = nil
    @State private var showDeleteConfirmation = false
    @State private var showCreateSheet = false
    
    private let repo = FactRepository.shared

    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Collections")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Theme.darkGreenHeading)
                        
                        Text("Organize your favorite facts")
                            .font(.system(size: 14))
                            .foregroundColor(Theme.darkGreenBody)
                    }
                    .padding(.top, 12)
                    
                    // Create New Collection Button
                    NeumorphicButton("Create New Collection", icon: "folder.badge.plus") {
                        print("Create new collection tapped")
                        showCreateSheet = true
                    }
                    .padding(.top, 4)
                    
                    if appState.collections.isEmpty {
                        // Empty state
                        VStack(spacing: 16) {
                            Image(systemName: "folder.badge.plus")
                                .font(.system(size: 48))
                                .foregroundColor(Theme.darkGreenBody.opacity(0.6))
                            
                            Text("No collections yet")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Theme.darkGreenHeading)
                            
                            Text("Create a collection to organize and save your favorite facts")
                                .font(.system(size: 14))
                                .foregroundColor(Theme.darkGreenBody)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                    } else {
                        // Collections count
                        Text("\(appState.collections.count) \(appState.collections.count == 1 ? "collection" : "collections")")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                        
                        // Collections grid/list
        VStack(spacing: 12) {
                            ForEach(appState.collections) { collection in
                                CollectionCard(
                                    collection: collection,
                                    onTap: {
                                        print("Collection tapped: \(collection.name)")
                                        router.push(.collectionDetail(id: collection.id))
                                    },
                                    onDelete: {
                                        collectionToDelete = collection
                                        showDeleteConfirmation = true
                                    }
                                )
                            }
                        }
                    }
                    
                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showCreateSheet) {
            CollectionNamePromptView(collectionID: nil)
                .environmentObject(appState)
                .environmentObject(supabase)
        }
        .confirmationDialog(
            "Delete Collection?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let collection = collectionToDelete {
                    print("Deleting collection: \(collection.id)")
                    appState.deleteCollection(id: collection.id)
                    collectionToDelete = nil
                }
            }
            Button("Cancel", role: .cancel) {
                collectionToDelete = nil
            }
        } message: {
            if let collection = collectionToDelete {
                Text("This will permanently delete \"\(collection.name)\" and all \(collection.factIDs.count) fact\(collection.factIDs.count == 1 ? "" : "s") in it. This action cannot be undone.")
            }
        }
    }
}

// MARK: - Collection Card

private struct CollectionCard: View {
    let collection: FactCollection
    let onTap: () -> Void
    let onDelete: () -> Void
    
    @StateObject private var factManager = FactManager.shared
    @EnvironmentObject private var appState: AppState
    
    private let repo = FactRepository.shared
    
    @State private var previewFact: FactItem? = nil
    
    var body: some View {
        Button(action: {
            onTap()
        }) {
            VStack(alignment: .leading, spacing: 12) {
                // Header row
                HStack(spacing: 12) {
                    // Collection icon
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.blue.opacity(0.2), Color.cyan.opacity(0.15)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 48, height: 48)
                        
                        Image(systemName: "folder.fill")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.blue)
                    }
                    
                    // Collection name and count
                    VStack(alignment: .leading, spacing: 4) {
                        Text(collection.name)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.primary)
                            .lineLimit(1)
                        
                        Text("\(collection.factIDs.count) \(collection.factIDs.count == 1 ? "fact" : "facts")")
                            .font(.system(size: 13, weight: .regular))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    // Chevron
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary.opacity(0.5))
                }
                
                // Preview fact text (if available)
                if let preview = previewFact {
                    Text(preview.text)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 4)
                } else if !collection.factIDs.isEmpty {
                    // Loading or placeholder
                    Text("Loading preview...")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(.secondary.opacity(0.6))
                        .italic()
                        .padding(.top, 4)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.9))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.black.opacity(0.08), lineWidth: 1)
            )
            .shadow(
                color: Color.black.opacity(0.06),
                radius: 8,
                x: 0,
                y: 2
            )
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) {
                onDelete()
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                onDelete()
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .onAppear {
            loadPreview()
        }
        .onChange(of: collection.factIDs) { _, _ in
            loadPreview()
        }
    }
    
    private func loadPreview() {
        // Load the first fact as preview
        guard let firstFactID = collection.factIDs.first else {
            previewFact = nil
            return
        }
        
        if let factItem = repo.fact(by: firstFactID, appState: appState) {
            previewFact = factItem
        } else {
            previewFact = nil
        }
    }
}
