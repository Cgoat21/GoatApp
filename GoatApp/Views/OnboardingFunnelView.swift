import SwiftUI

private enum OnboardingStep: Int, CaseIterable {
    case welcome = 0
    case question1
    case question2
    case question3
    case interests
    case paywall
}

struct OnboardingFunnelView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: Router
    @StateObject private var categoryManager = DynamicCategoryManager.shared

    @State private var currentStep: OnboardingStep = .welcome
    @State private var selectedTopicIDs: Set<String> = []

    private var stepIndex: Int { currentStep.rawValue }
    private var totalSteps: Int { OnboardingStep.allCases.count }

    var body: some View {
        ZStack(alignment: .top) {
            AppBackground()

            VStack(spacing: 0) {
                progressDots
                    .padding(.top, 12)
                    .padding(.bottom, 8)

                Group {
                    switch currentStep {
                    case .welcome:
                        welcomeStep
                    case .question1:
                        questionStep1
                    case .question2:
                        questionStep2
                    case .question3:
                        questionStep3
                    case .interests:
                        interestsStep
                    case .paywall:
                        paywallStep
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    private var progressDots: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalSteps, id: \.self) { index in
                Circle()
                    .fill(index <= stepIndex ? Theme.darkGreenIcon : Theme.darkGreenBody.opacity(0.4))
                    .frame(width: 8, height: 8)
            }
        }
    }

    // MARK: - Welcome Step

    private var welcomeStep: some View {
        VStack(spacing: 24) {
            Spacer()
            welcomeHeroVisual
            VStack(spacing: 12) {
                Text("Become the most interesting person in the room")
                    .font(.largeTitle.bold())
                    .foregroundColor(Theme.darkGreenHeading)
                    .multilineTextAlignment(.center)
                Text("Join thousands of curious minds who learn something new every day.")
                    .font(.subheadline)
                    .foregroundColor(Theme.darkGreenBody)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal)
            Spacer()
            Button {
                withAnimation { currentStep = .question1 }
            } label: {
                Text("Get started")
                    .font(.headline)
                    .foregroundColor(Theme.buttonTextDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.whiteButtonBackground)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }

    private var welcomeHeroVisual: some View {
        ZStack {
            // Background orbs - soft gradient circles for depth
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Theme.darkGreenIcon.opacity(0.25),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 100
                    )
                )
                .frame(width: 200, height: 200)
                .blur(radius: 30)
                .offset(x: -60, y: -40)
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(0.12),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 80
                    )
                )
                .frame(width: 160, height: 160)
                .blur(radius: 25)
                .offset(x: 70, y: 30)
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Theme.darkGreenIcon.opacity(0.15),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 60
                    )
                )
                .frame(width: 120, height: 120)
                .blur(radius: 20)
                .offset(x: 40, y: -60)
            // Outer glow - concentric halos around icon
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Theme.darkGreenIcon.opacity(0.35),
                                Theme.darkGreenIcon.opacity(0.1),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 20,
                            endRadius: 90
                        )
                    )
                    .frame(width: 180, height: 180)
                    .blur(radius: 8)
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Theme.darkGreenIcon.opacity(0.2),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 30,
                            endRadius: 70
                        )
                    )
                    .frame(width: 140, height: 140)
                    .blur(radius: 4)
                // Hero icon
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(Theme.darkGreenIcon)
            }
        }
        .padding(.vertical, 20)
    }

    // MARK: - Question Steps

    private func questionStep(
        title: String,
        subtitle: String,
        options: [String],
        selectedIndex: Int?,
        onSelect: @escaping (Int) -> Void,
        onBack: @escaping () -> Void,
        onNext: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                Text(title)
                    .font(.largeTitle.bold())
                    .foregroundColor(Theme.darkGreenHeading)
                    .multilineTextAlignment(.center)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(Theme.darkGreenBody)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 24)
            .padding(.horizontal)
            .padding(.bottom, 24)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                        Button {
                            onSelect(index)
                        } label: {
                            HStack {
                                Text(option)
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(selectedIndex == index ? .white : Theme.buttonTextDark)
                                    .multilineTextAlignment(.leading)
                                Spacer()
                                if selectedIndex == index {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.white)
                                }
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity)
                            .background(selectedIndex == index ? Theme.darkGreenIcon : Theme.whiteButtonBackground)
                            .cornerRadius(12)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)
            }

            HStack(spacing: 16) {
                Button(action: onBack) {
                    Text("Back")
                        .font(.headline)
                        .foregroundColor(Theme.darkGreenBody)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                Button(action: onNext) {
                    Text("Next")
                        .font(.headline)
                        .foregroundColor(Theme.buttonTextDark)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Theme.whiteButtonBackground)
                        .cornerRadius(12)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 20)
            .background(Color(red: 0.12, green: 0.30, blue: 0.24).opacity(0.95))
        }
    }

    @State private var q1Selected: Int? = nil
    @State private var q2Selected: Int? = nil
    @State private var q3Selected: Int? = nil

    private var questionStep1: some View {
        questionStep(
            title: "What do you want to gain?",
            subtitle: "Smart people never stop learning.",
            options: [
                "Impress at dinner parties",
                "Stay intellectually sharp",
                "Become a better conversationalist",
                "Feed my endless curiosity"
            ],
            selectedIndex: q1Selected,
            onSelect: { q1Selected = $0 },
            onBack: { withAnimation { currentStep = .welcome } },
            onNext: { withAnimation { currentStep = .question2 } }
        )
    }

    private var questionStep2: some View {
        questionStep(
            title: "How do you see yourself?",
            subtitle: "The best version of you is one fact away.",
            options: [
                "The person who always has an interesting fact",
                "A lifelong learner",
                "Someone who never stops growing",
                "The curious one in the room"
            ],
            selectedIndex: q2Selected,
            onSelect: { q2Selected = $0 },
            onBack: { withAnimation { currentStep = .question1 } },
            onNext: { withAnimation { currentStep = .question3 } }
        )
    }

    private var questionStep3: some View {
        questionStep(
            title: "What's your learning style?",
            subtitle: "Knowledge compounds – one fact at a time.",
            options: [
                "Bite-sized, daily doses",
                "Deep dives when I'm interested",
                "Surprise me with unexpected facts",
                "Whatever keeps me coming back"
            ],
            selectedIndex: q3Selected,
            onSelect: { q3Selected = $0 },
            onBack: { withAnimation { currentStep = .question2 } },
            onNext: { withAnimation { currentStep = .interests } }
        )
    }

    // MARK: - Interests Step

    private var interestsStep: some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                Text("Curate your feed")
                    .font(.largeTitle.bold())
                    .foregroundColor(Theme.darkGreenHeading)
                Text("Pick what fascinates you – we'll make you look good.")
                    .font(.subheadline)
                    .foregroundColor(Theme.darkGreenBody)
            }
            .padding(.top, 24)
            .padding(.horizontal)
            .padding(.bottom, 20)

            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(categoryManager.categories.filter { $0.factCount >= 5 }) { category in
                        FunnelTopicCard(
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

            VStack(spacing: 12) {
                HStack(spacing: 16) {
                    Button {
                        withAnimation { currentStep = .question3 }
                    } label: {
                        Text("Back")
                            .font(.headline)
                            .foregroundColor(Theme.darkGreenBody)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                    Button {
                        withAnimation { currentStep = .paywall }
                    } label: {
                        Text("Continue")
                            .font(.headline)
                            .foregroundColor(Theme.buttonTextDark)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(selectedTopicIDs.isEmpty ? Theme.darkGreenBody.opacity(0.5) : Theme.whiteButtonBackground)
                            .cornerRadius(12)
                    }
                    .disabled(selectedTopicIDs.isEmpty)
                }
                if selectedTopicIDs.isEmpty {
                    Text("Select at least one topic to continue")
                        .font(.caption)
                        .foregroundColor(Theme.darkGreenBody.opacity(0.8))
                } else {
                    Text("\(selectedTopicIDs.count) topic\(selectedTopicIDs.count == 1 ? "" : "s") selected")
                        .font(.caption)
                        .foregroundColor(Theme.darkGreenBody.opacity(0.8))
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 20)
            .background(Color(red: 0.12, green: 0.30, blue: 0.24).opacity(0.95))
        }
        .onAppear {
            if selectedTopicIDs.isEmpty {
                selectedTopicIDs = ["general"]
            }
        }
    }

    // MARK: - Paywall Step (full page)

    private var paywallStep: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                Text("Unlock your full potential")
                    .font(.title2.bold())
                    .foregroundColor(Theme.darkGreenHeading)
                    .multilineTextAlignment(.center)
                Text("Join thousands of curious minds who learn something new every day.")
                    .font(.subheadline)
                    .foregroundColor(Theme.darkGreenBody)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 16)
            .padding(.horizontal, 24)
            .padding(.bottom, 12)

            PaywallView(onDismissForOnboarding: finishOnboarding)
                .environmentObject(appState)
                .environmentObject(router)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            Button {
                finishOnboarding()
            } label: {
                Text("Continue to app")
                    .font(.headline)
                    .foregroundColor(Theme.darkGreenBody)
            }
            .padding(.bottom, 24)
        }
    }

    private func finishOnboarding() {
        appState.completeOnboarding(with: selectedTopicIDs)
    }
}

private struct FunnelTopicCard: View {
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
                        .foregroundStyle(isSelected && !isLocked ? .white : Theme.buttonTextDark)
                    Text(category.name)
                        .font(.headline)
                        .foregroundStyle(isSelected && !isLocked ? .white : Theme.buttonTextDark)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 100)
                .padding(.vertical, 12)
                .background(
                    isLocked ? Theme.whiteButtonBackground.opacity(0.5) : (isSelected ? Theme.darkGreenIcon : Theme.whiteButtonBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isLocked ? Theme.darkGreenBody.opacity(0.3) : (isSelected ? Theme.darkGreenIcon : Theme.darkGreenBody.opacity(0.3)), lineWidth: isSelected ? 2 : 1)
                )
                .cornerRadius(12)
                .blur(radius: isLocked ? 1.5 : 0)
                if category.isPremium && !appState.isPremium {
                    VStack {
                        HStack {
                            Spacer()
                            Image(systemName: "crown.fill")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0))
                                .padding(8)
                                .background(Circle().fill(Color.black.opacity(0.3)))
                                .padding(4)
                        }
                        Spacer()
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(isLocked)
    }
}

#Preview {
    OnboardingFunnelView()
        .environmentObject(AppState())
        .environmentObject(Router())
}
