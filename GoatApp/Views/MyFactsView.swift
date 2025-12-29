import SwiftUI

struct MyFactsView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    
    var body: some View {
        List {
            if appState.userFacts.isEmpty {
                Section {
                    VStack(spacing: 12) {
                        Image(systemName: "plus.circle")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("You haven't added any facts yet.")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        Text("Tap + to create your first one.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                }
            } else {
                ForEach(appState.userFacts) { fact in
                    MyFactRow(fact: fact)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                appState.deleteUserFact(id: fact.id)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            
                            ShareLink(item: fact.text) {
                                Label("Share", systemImage: "square.and.arrow.up")
                            }
                            .tint(.blue)
                        }
                        .onTapGesture {
                            router.push(.editMyFact(id: fact.id))
                        }
                }
            }
        }
        .navigationTitle("My Facts")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    router.push(.addMyFact)
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
    }
}

private struct MyFactRow: View {
    let fact: FactItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(fact.text)
                .font(.system(size: 16, weight: .medium))
                .lineLimit(2)
                .foregroundStyle(.primary)
            
            HStack(spacing: 8) {
                // Topic label
                if let topic = TopicsCatalog.topic(withID: fact.topicID) {
                    Label(topic.title, systemImage: topic.icon)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                // Created date
                Text(createdDateString)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
    
    private var createdDateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter.string(from: fact.createdAt)
    }
}

#Preview {
    NavigationStack {
        MyFactsView()
            .environmentObject(AppState())
            .environmentObject(Router())
    }
}
