import SwiftUI

struct TopicFeedPlaceholderView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState

    let topicID: String
    let subtopicID: String?

    var body: some View {
        VStack(spacing: 12) {
            Text("Topic: \(topicID)")
                .font(.title2.bold())
            if let sub = subtopicID {
                Text("Subtopic: \(sub)")
                    .foregroundStyle(.secondary)
            }
            Button("Start Swiping") {
                appState.setFeedFilter(topicID: topicID, subtopicID: subtopicID)
                router.popToRoot()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .navigationTitle("Topic Feed")
    }
}
