import SwiftUI

struct ManageInterestsView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    @StateObject private var categoryManager = DynamicCategoryManager.shared
    @State private var selectedTopicIDs: Set<String> = []
    
    // Show all categories (premium categories will be locked for non-premium users)
    private var availableCategories: [DynamicCategory] {
        return categoryManager.categories.filter { $0.factCount >= 5 }
    }
    
    // Check if a category is General (the only free category)
    private func isGeneralCategory(_ category: DynamicCategory) -> Bool {
        let nameLower = category.name.lowercased()
        let topicIDLower = category.topicID.lowercased()
        return nameLower == "general" || 
               topicIDLower == "general" || 
               nameLower.contains("general") ||
               nameLower.contains("did you know") || 
               nameLower.contains("didyouknow") ||
               topicIDLower == "didyouknow"
    }
    
    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 0) {
                // Topics Grid
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(availableCategories) { category in
                            TopicSelectionCard(
                                category: category,
                                isSelected: selectedTopicIDs.contains(category.topicID),
                                isPremium: category.isPremium,
                                isLocked: category.isPremium && !appState.isPremium && !isGeneralCategory(category)
                            ) {
                                // For non-premium users, only allow selecting general category
                                if !appState.isPremium && !isGeneralCategory(category) {
                                    // Show premium upgrade prompt
                                    router.showPremiumSheet = true
                                    return
                                }
                                
                                if selectedTopicIDs.contains(category.topicID) {
                                    selectedTopicIDs.remove(category.topicID)
                                } else {
                                    selectedTopicIDs.insert(category.topicID)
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
                            // Select All - for non-premium, only select general category
                            if appState.isPremium {
                                selectedTopicIDs = Set(availableCategories.map { $0.topicID })
                            } else {
                                // Only select general category for non-premium users
                                let generalCategories = availableCategories.filter { isGeneralCategory($0) }
                                selectedTopicIDs = Set(generalCategories.map { $0.topicID })
                            }
                        } label: {
                            Text("Select All")
                                .font(.subheadline)
                                .foregroundColor(Theme.darkGreenIcon)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Theme.darkGreenIcon.opacity(0.2))
                                .cornerRadius(10)
                        }
                        
                        Button {
                            // Clear All (empty set = ALL topics)
                            selectedTopicIDs = []
                        } label: {
                            Text("Clear All")
                                .font(.subheadline)
                                .foregroundColor(Theme.darkGreenIcon)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Theme.darkGreenIcon.opacity(0.2))
                                .cornerRadius(10)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Save Button
                    Button {
                        var finalSelection = selectedTopicIDs
                        if !appState.isPremium {
                            let generalTopicIDs = availableCategories.filter { isGeneralCategory($0) }.map { $0.topicID }
                            finalSelection = selectedTopicIDs.filter { generalTopicIDs.contains($0) }
                        }
                        appState.setInterests(finalSelection)
                        router.pop()
                        // Show subscription offer after saving preferences (non-premium conversion funnel)
                        if !appState.isPremium {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                router.showPremiumSheet = true
                            }
                        }
                    } label: {
                        Text("Save")
                            .font(.headline)
                            .foregroundColor(Theme.buttonTextDark)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Theme.whiteButtonBackground)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    
                    // Selection count info
                    if selectedTopicIDs.isEmpty {
                        Text("No topics selected = All topics shown")
                            .font(.caption)
                            .foregroundColor(Theme.darkGreenBody)
                            .padding(.horizontal)
                    } else {
                        Text("\(selectedTopicIDs.count) topic\(selectedTopicIDs.count == 1 ? "" : "s") selected")
                            .font(.caption)
                            .foregroundColor(Theme.darkGreenBody)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical, 20)
                .background(Color(red: 0.12, green: 0.30, blue: 0.24).opacity(0.95))
            }
            .navigationTitle("Your Interests")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                // Initialize selection from appState
                selectedTopicIDs = appState.selectedInterestTopicIDs
            }
        }
    }
}

private struct TopicSelectionCard: View {
    let category: DynamicCategory
    let isSelected: Bool
    let isPremium: Bool
    let isLocked: Bool
    let action: () -> Void
    
    init(category: DynamicCategory, isSelected: Bool, isPremium: Bool = false, isLocked: Bool = false, action: @escaping () -> Void) {
        self.category = category
        self.isSelected = isSelected
        self.isPremium = isPremium
        self.isLocked = isLocked
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 8) {
                    Image(systemName: category.iconName)
                        .font(.title2)
                        .foregroundStyle(isSelected ? .white : (isLocked ? Theme.darkGreenBody : Theme.buttonTextDark))
                    
                    Text(category.name)
                        .font(.headline)
                        .foregroundStyle(isSelected ? .white : (isLocked ? Theme.darkGreenBody : Theme.buttonTextDark))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 100)
                .padding(.vertical, 12)
                .background(
                    isSelected ? Theme.darkGreenIcon : (isLocked ? Theme.whiteButtonBackground.opacity(0.5) : Theme.whiteButtonBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isSelected ? Theme.darkGreenIcon : Theme.darkGreenBody.opacity(0.3), lineWidth: isSelected ? 2 : 1)
                )
                .cornerRadius(12)
                
                // Gold crown icon for premium/locked categories
                if isLocked {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0)) // Gold color
                        .shadow(color: Color.black.opacity(0.4), radius: 3, x: 0, y: 1)
                        .padding(8)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(isLocked && !isSelected) // Disable if locked and not already selected
    }
}

#Preview {
    ManageInterestsView()
        .environmentObject(AppState())
}

