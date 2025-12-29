import SwiftUI

struct OnboardingInterestsView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selectedTopicIDs: Set<String> = []
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 12) {
                Text("What interests you?")
                    .font(.largeTitle.bold())
                Text("Select topics to personalize your feed")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 40)
            .padding(.horizontal)
            .padding(.bottom, 24)
            
            // Topics Grid
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(TopicsCatalog.all) { topic in
                        TopicSelectionCard(
                            topic: topic,
                            isSelected: selectedTopicIDs.contains(topic.id)
                        ) {
                            if selectedTopicIDs.contains(topic.id) {
                                selectedTopicIDs.remove(topic.id)
                            } else {
                                selectedTopicIDs.insert(topic.id)
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
            
            // Continue Button
            VStack(spacing: 12) {
                Button {
                    appState.completeOnboarding(with: selectedTopicIDs)
                } label: {
                    Text("Continue")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(selectedTopicIDs.isEmpty ? Color.gray : Color.blue)
                        .cornerRadius(12)
                }
                .disabled(selectedTopicIDs.isEmpty)
                
                if selectedTopicIDs.isEmpty {
                    Text("Select at least one topic to continue")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("\(selectedTopicIDs.count) topic\(selectedTopicIDs.count == 1 ? "" : "s") selected")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 20)
            .background(Color(.systemBackground))
        }
        .background(Color(.systemGroupedBackground))
    }
}

private struct TopicSelectionCard: View {
    let topic: TopicsCatalog.Topic
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: topic.icon)
                    .font(.title2)
                    .foregroundStyle(isSelected ? .white : .primary)
                
                Text(topic.title)
                    .font(.headline)
                    .foregroundStyle(isSelected ? .white : .primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 100)
            .padding(.vertical, 12)
            .background(
                isSelected ? Color.blue : Color(.systemBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.gray.opacity(0.3), lineWidth: isSelected ? 2 : 1)
            )
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    OnboardingInterestsView()
        .environmentObject(AppState())
}

