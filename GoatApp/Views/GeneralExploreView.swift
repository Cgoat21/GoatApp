import SwiftUI

struct GeneralExploreView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState

    @State private var searchText: String = ""

    private var filteredTopics: [ExploreTopic] {
        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return ExploreCatalog.all }
        return ExploreCatalog.all.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                quickActions
                section(title: "For You", topics: ExploreCatalog.forYou)
                section(title: "Popular", topics: ExploreCatalog.popular)
                section(title: "Free Content", topics: ExploreCatalog.free)
            }
            .padding(.horizontal)
            .padding(.bottom, 24)
        }
        .searchable(text: $searchText, prompt: "Search topics")
        .navigationTitle("Explore Topics")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Header
    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Explore Topics")
                .font(.largeTitle.bold())
            Text("Swipe to learn something new.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top)
    }

    // MARK: - Quick Actions
    private var quickActions: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            Button {
                router.push(.likedFacts)
            } label: { QuickActionCard(title: "Liked Facts", systemImage: "heart.text.square") }

            Button {
                router.push(.myFacts)
            } label: { QuickActionCard(title: "My Facts", systemImage: "plus.square.on.square") }

            Button {
                router.push(.collections)
            } label: { QuickActionCard(title: "Collections", systemImage: "rectangle.stack") }

            Button {
                router.push(.recentQuotes)
            } label: { QuickActionCard(title: "Recent Quotes", systemImage: "clock.arrow.circlepath") }
        }
    }

    // MARK: - Sections
    private func section(title: String, topics: [ExploreTopic]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.title2.bold())
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(topics) { topic in
                        Button {
                            appState.setFeedFilter(topicID: topic.id, subtopicID: nil)
                            router.popToRoot()
                        } label: {
                            TopicCard(topic: topic)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }
}

private struct TopicCard: View {
    let topic: ExploreTopic
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: topic.icon)
                Text(topic.title).font(.headline)
            }
            Text(topic.subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding(12)
        .frame(width: 220, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

private struct QuickActionCard: View {
    let title: String
    let systemImage: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: systemImage)
                .font(.title3)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text("")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct TopicExploreView: View {
    let topic: ExploreTopic
    var body: some View {
        List {
            if !topic.subtopics.isEmpty {
                Section("Subtopics") {
                    ForEach(topic.subtopics) { s in
                        Text(s.title)
                    }
                }
            }
            Section {
                NavigationLink("Start Swiping") {
                    // Placeholder: come back to Home with this topic filtered later
                    Text("Swipe feed for \(topic.title) coming soon…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(.systemBackground))
                }
            }
        }
        .navigationTitle(topic.title)
    }
}
