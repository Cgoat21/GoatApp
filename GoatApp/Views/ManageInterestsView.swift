import SwiftUI

struct ManageInterestsView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    @State private var selectedTopicIDs: Set<String> = []
    
    var body: some View {
        VStack(spacing: 0) {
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
                    .padding(.vertical, 16)
                }
                
                // Action Buttons
                VStack(spacing: 12) {
                    // Select All / Clear All buttons
                    HStack(spacing: 12) {
                        Button {
                            // Select All
                            selectedTopicIDs = Set(TopicsCatalog.all.map { $0.id })
                        } label: {
                            Text("Select All")
                                .font(.subheadline)
                                .foregroundColor(.blue)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(10)
                        }
                        
                        Button {
                            // Clear All (empty set = ALL topics)
                            selectedTopicIDs = []
                        } label: {
                            Text("Clear All")
                                .font(.subheadline)
                                .foregroundColor(.blue)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(10)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Save Button
                    Button {
                        appState.setInterests(selectedTopicIDs)
                        router.pop()
                    } label: {
                        Text("Save")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    
                    // Selection count info
                    if selectedTopicIDs.isEmpty {
                        Text("No topics selected = All topics shown")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)
                    } else {
                        Text("\(selectedTopicIDs.count) topic\(selectedTopicIDs.count == 1 ? "" : "s") selected")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical, 20)
                .background(Color(.systemBackground))
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Your Interests")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                // Initialize selection from appState
                selectedTopicIDs = appState.selectedInterestTopicIDs
            }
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
    ManageInterestsView()
        .environmentObject(AppState())
}

