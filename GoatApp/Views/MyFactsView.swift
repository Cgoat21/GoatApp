import SwiftUI

struct MyFactsView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    
    @State private var factToDelete: FactItem? = nil
    @State private var showDeleteConfirmation = false

    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text("My Facts")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Text("Your custom facts and quotes")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 12)
                    
                    // Add New Fact Button
                    NeumorphicButton("Add New Fact", icon: "plus.circle.fill") {
                        print("Add new fact tapped")
                        router.push(.addMyFact)
                    }
                    .padding(.top, 4)
                    
                    // Delete instructions
                    if !appState.userFacts.isEmpty {
                        Text("Swipe right or long-press to delete")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Theme.darkGreenBody)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 8)
                            .padding(.bottom, 4)
                    }
                    
                    if appState.userFacts.isEmpty {
                        // Empty state
                        VStack(spacing: 16) {
                            Image(systemName: "lightbulb")
                                .font(.system(size: 48))
                                .foregroundColor(Theme.darkGreenBody.opacity(0.6))
                            
                            Text("No facts yet")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Theme.darkGreenHeading)
                            
                            Text("Create your first custom fact to get started")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                    } else {
                        // Facts count
                        Text("\(appState.userFacts.count) \(appState.userFacts.count == 1 ? "fact" : "facts")")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                        
                        // Facts list
                        VStack(spacing: 12) {
                            ForEach(appState.userFacts) { fact in
                                MyFactCard(
                                    fact: fact,
                                    onTap: {
                                        print("My fact tapped: \(fact.id)")
                                        router.push(.editMyFact(id: fact.id))
                                    },
                                    onDelete: {
                                        factToDelete = fact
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
        .confirmationDialog(
            "Delete Fact?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let fact = factToDelete {
                    print("Deleting fact: \(fact.id)")
                    appState.deleteUserFact(id: fact.id)
                    factToDelete = nil
                }
            }
            Button("Cancel", role: .cancel) {
                factToDelete = nil
            }
        } message: {
            if let fact = factToDelete {
                Text("This will permanently delete \"\(fact.text.prefix(50))\(fact.text.count > 50 ? "..." : "")\". This action cannot be undone.")
            }
        }
        .onChange(of: appState.userFacts) { _, _ in
            // Refresh view when facts change
        }
    }
}

// MARK: - My Fact Card

private struct MyFactCard: View {
    let fact: FactItem
    let onTap: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        Button(action: {
            onTap()
        }) {
            VStack(alignment: .leading, spacing: 12) {
                // Fact text
                        Text(fact.text)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                    .lineLimit(4)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                // Metadata row
                HStack(spacing: 12) {
                    // Topic label
                    if let category = DynamicCategoryManager.shared.categories.first(where: { $0.topicID == fact.topicID }) {
                        HStack(spacing: 4) {
                            Image(systemName: category.iconName)
                                .font(.system(size: 11))
                            Text(category.name)
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color.secondary.opacity(0.1))
                        )
                    }
                    
                    Spacer()
                    
                    // Edit indicator
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.mint.opacity(0.7))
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
    }
}
