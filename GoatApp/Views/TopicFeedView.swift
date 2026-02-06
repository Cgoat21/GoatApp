import SwiftUI

struct TopicFeedView: View {
    let topic: Topic
    @StateObject private var vm = FeedViewModel()

    var body: some View {
        List {
            ForEach(vm.items.filter { $0.topic == topic }) { item in
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.text)
                        .font(.system(size: 18, weight: .semibold, design: .serif))
                }
                .padding(.vertical, 8)
            }
        }
        .navigationTitle(topic.title)
    }
}
