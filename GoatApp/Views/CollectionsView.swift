import SwiftUI

struct CollectionsView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var supabase: SupabaseService
    @EnvironmentObject private var syncEngine: SyncEngine
    @State private var showCreateSheet = false
    @State private var collectionToRename: UUID? = nil
    @State private var showRenameSheet = false
    @State private var collectionToDelete: UUID? = nil
    @State private var showDeleteConfirmation = false
    
    var body: some View {
        List {
            // Sync banner at top if eligible (compact)
            if appState.shouldShowSyncBanner && supabase.sessionUserID == nil {
                Section {
                    SyncBannerView()
                        .environmentObject(syncEngine)
                        .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 8, trailing: 16))
                        .listRowBackground(Color.clear)
                }
            }
            
            if appState.collections.isEmpty {
                Section {
                    VStack(spacing: 16) {
                        Image(systemName: "folder")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("No collections yet")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        Button {
                            showCreateSheet = true
                        } label: {
                            Text("Create Collection")
                                .font(.subheadline)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(.blue, in: Capsule())
                                .foregroundStyle(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                }
            } else {
                ForEach(appState.collections) { collection in
                    CollectionListItemView(collection: collection)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button {
                                collectionToRename = collection.id
                                showRenameSheet = true
                            } label: {
                                Label("Rename", systemImage: "pencil")
                            }
                            .tint(.blue)
                            
                            Button(role: .destructive) {
                                collectionToDelete = collection.id
                                showDeleteConfirmation = true
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .onTapGesture {
                            router.push(.collectionDetail(id: collection.id))
                        }
                }
            }
        }
        .navigationTitle("Collections")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showCreateSheet = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showCreateSheet) {
            CollectionNamePromptView(collectionID: nil)
                .environmentObject(appState)
                .environmentObject(supabase)
        }
        .sheet(isPresented: $showRenameSheet) {
            CollectionNamePromptView(collectionID: collectionToRename)
                .environmentObject(appState)
                .environmentObject(supabase)
        }
        .confirmationDialog("Delete Collection?", isPresented: $showDeleteConfirmation, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                if let id = collectionToDelete {
                    appState.deleteCollection(id: id)
                }
                collectionToDelete = nil
            }
            Button("Cancel", role: .cancel) {
                collectionToDelete = nil
            }
        } message: {
            if let id = collectionToDelete,
               let collection = appState.collections.first(where: { $0.id == id }) {
                Text("This will delete \"\(collection.name)\" and remove all \(collection.factIDs.count) saved facts from it. This action cannot be undone.")
            }
        }
    }
}

private struct CollectionListItemView: View {
    let collection: FactCollection
    
    var body: some View {
        HStack {
            Image(systemName: "folder.fill")
                .foregroundStyle(.blue)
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
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        CollectionsView()
            .environmentObject(AppState())
            .environmentObject(Router())
    }
}
