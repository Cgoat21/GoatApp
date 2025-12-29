import SwiftUI

struct GeneralHubView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showLikedPlaceholder = false

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                Text("Explore Topics")
                    .font(.largeTitle.bold())
                    .padding(.horizontal)
                    .padding(.top)

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(Topic.allCases) { topic in
                        NavigationLink(value: topic) {
                            TopicTile(topic: topic)
                        }
                    }
                }
                .padding(.horizontal)

                HStack(alignment: .top, spacing: 16) {
                    Spacer()
                    VStack(spacing: 10) {
                        Button {
                            showLikedPlaceholder = true
                        } label: {
                            Label("Liked Posts", systemImage: "heart.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .padding(.vertical, 10)
                                .padding(.horizontal, 12)
                                .background(.ultraThinMaterial, in: Capsule())
                        }

                        NavigationLink(destination: ThemesView().environmentObject(appState)) {
                            Label("Themes", systemImage: "photo.on.rectangle")
                                .font(.system(size: 15, weight: .semibold))
                                .padding(.vertical, 10)
                                .padding(.horizontal, 12)
                                .background(.ultraThinMaterial, in: Capsule())
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
        }
        .navigationDestination(for: Topic.self) { topic in
            TopicFeedView(topic: topic)
        }
        .alert("Liked Posts", isPresented: $showLikedPlaceholder) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This will show liked posts in a future update.")
        }
    }
}

private struct TopicTile: View {
    let topic: Topic
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: topic.systemImage)
                .font(.title2)
                .foregroundStyle(.primary)
            Text(topic.title)
                .font(.headline)
        }
        .frame(maxWidth: .infinity, minHeight: 100)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
