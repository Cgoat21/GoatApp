import SwiftUI

struct OnboardingInterestsView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var categoryManager = DynamicCategoryManager.shared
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
                    ForEach(categoryManager.categories.filter { $0.factCount >= 5 }) { category in
                        TopicSelectionCard(
                            category: category,
                            isSelected: selectedTopicIDs.contains(category.topicID)
                        ) {
                            if selectedTopicIDs.contains(category.topicID) {
                                selectedTopicIDs.remove(category.topicID)
                            } else {
                                selectedTopicIDs.insert(category.topicID)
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
                        .background(selectedTopicIDs.isEmpty ? AppTheme.textTertiary : AppTheme.accent)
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
            .background(AppTheme.bg)
        }
        .background(AppTheme.bg)
    }
}

private struct TopicSelectionCard: View {
    let category: DynamicCategory
    let isSelected: Bool
    let action: () -> Void
    @EnvironmentObject private var appState: AppState
    
    private var isLocked: Bool {
        category.isPremium && !appState.isPremium
    }
    
    var body: some View {
        Button(action: action) {
            ZStack {
                VStack(spacing: 8) {
                    Image(systemName: category.iconName)
                        .font(.title2)
                        .foregroundStyle(isSelected && !isLocked ? .white : .primary)
                    
                    Text(category.name)
                        .font(.headline)
                        .foregroundStyle(isSelected && !isLocked ? .white : .primary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 100)
                .padding(.vertical, 12)
                .background(
                    isLocked ? AppTheme.surface.opacity(0.5) : (isSelected ? AppTheme.accent : AppTheme.surface)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isLocked ? AppTheme.divider : (isSelected ? AppTheme.accent : AppTheme.divider), lineWidth: isSelected ? 2 : 1)
                )
                .cornerRadius(12)
                .blur(radius: isLocked ? 1.5 : 0) // Apply blur if locked
                
                // Premium crown overlay (gold crown for non-premium users)
                if category.isPremium && !appState.isPremium {
                    VStack {
                        HStack {
                            Spacer()
                            Image(systemName: "crown.fill")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0)) // Gold color
                                .shadow(color: Color.black.opacity(0.4), radius: 3, x: 0, y: 1)
                                .padding(8)
                                .background(
                                    Circle()
                                        .fill(Color.black.opacity(0.3))
                                )
                                .padding(4)
                        }
                        Spacer()
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(isLocked) // Disable button if locked
    }
}

#Preview {
    OnboardingInterestsView()
        .environmentObject(AppState())
}

