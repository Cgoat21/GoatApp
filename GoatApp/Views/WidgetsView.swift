//
//  WidgetsView.swift
//  GoatApp
//
//  User-friendly instructions for adding home and lock screen widgets
//

import SwiftUI
import WidgetKit
#if canImport(UIKit)
import UIKit
#endif

struct WidgetsView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var appState: AppState
    @State private var homeScreenExpanded = false
    @State private var lockScreenExpanded = false
    @State private var troubleshootingExpanded = false
    @State private var showingRefreshAlert = false
    @State private var refreshSuccess = false
    
    var body: some View {
        ZStack {
            AppBackground()
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Widgets")
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(Theme.darkGreenHeading)
                    
                    Text("Add GoatApp widgets to your home screen and lock screen")
                        .font(.body)
                        .foregroundColor(Theme.darkGreenBody)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                
                // Widget Types Info
                WidgetTypesInfoCard()
                    .padding(.horizontal, 20)
                
                // Home Screen Widgets Section (Dropdown)
                ExpandableSection(
                    title: "Home Screen Widgets",
                    icon: "square.grid.2x2",
                    iconColor: Theme.darkGreenIcon,
                    isExpanded: $homeScreenExpanded
                ) {
                    VStack(alignment: .leading, spacing: 12) {
                        InstructionCard(
                            stepNumber: 1,
                            title: "Long press on your home screen",
                            description: "Tap and hold any empty area on your home screen until the apps start jiggling."
                        )
                        
                        InstructionCard(
                            stepNumber: 2,
                            title: "Tap the + button",
                            description: "Look for the + button in the top-left corner of your screen and tap it."
                        )
                        
                        InstructionCard(
                            stepNumber: 3,
                            title: "Search for GoatApp",
                            description: "Type 'GoatApp' in the search bar to find our widgets."
                        )
                        
                        InstructionCard(
                            stepNumber: 4,
                            title: "Choose a widget",
                            description: "Select either 'Fact of the Day' or 'Random Facts' widget, then choose your preferred size (Small, Medium, or Large)."
                        )
                        
                        InstructionCard(
                            stepNumber: 5,
                            title: "Add to home screen",
                            description: "Tap 'Add Widget' and position it where you want on your home screen."
                        )
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                
                Divider()
                    .background(Theme.darkGreenBody.opacity(0.4))
                    .padding(.horizontal, 20)
                
                // Lock Screen Widgets Section (Dropdown)
                ExpandableSection(
                    title: "Lock Screen Widgets",
                    icon: "lock.fill",
                    iconColor: Theme.darkGreenIcon,
                    isExpanded: $lockScreenExpanded
                ) {
                    VStack(alignment: .leading, spacing: 12) {
                        InstructionCard(
                            stepNumber: 1,
                            title: "Go to Settings",
                            description: "Open the Settings app on your iPhone."
                        )
                        
                        InstructionCard(
                            stepNumber: 2,
                            title: "Tap Face ID & Passcode",
                            description: "Enter your passcode when prompted."
                        )
                        
                        InstructionCard(
                            stepNumber: 3,
                            title: "Enable Lock Screen widgets",
                            description: "Scroll down and make sure 'Lock Screen widgets' is enabled."
                        )
                        
                        InstructionCard(
                            stepNumber: 4,
                            title: "Customize your lock screen",
                            description: "Long press on your lock screen, tap 'Customize', then tap the area below the time."
                        )
                        
                        InstructionCard(
                            stepNumber: 5,
                            title: "Add GoatApp widget",
                            description: "Tap the + button, search for 'GoatApp', and add your preferred widget."
                        )
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                
                // Widget Customization - Individual cards per widget
                FactOfDayWidgetCard()
                    .padding(.horizontal, 20)
                
                RandomFactsWidgetCard()
                    .padding(.horizontal, 20)
                
                // Quick Actions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Quick Actions")
                        .font(.headline)
                        .foregroundColor(Theme.darkGreenHeading)
                        .padding(.horizontal, 20)
                    
                    // Refresh Widgets Button
                    ActionButton(
                        icon: "arrow.clockwise",
                        title: "Refresh All Widgets",
                        description: "Update all widgets with latest facts",
                        color: Theme.darkGreenIcon
                    ) {
                        refreshAllWidgets()
                    }
                    .padding(.horizontal, 20)
                    
                    // Open Widget Gallery Button
                    ActionButton(
                        icon: "square.grid.2x2",
                        title: "Open Widget Gallery",
                        description: "Add or manage widgets",
                        color: Theme.darkGreenIcon
                    ) {
                        openWidgetGallery()
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.top, 8)
                
                // Troubleshooting Section
                ExpandableSection(
                    title: "Troubleshooting",
                    icon: "questionmark.circle",
                    iconColor: Theme.darkGreenIcon,
                    isExpanded: $troubleshootingExpanded
                ) {
                    VStack(alignment: .leading, spacing: 12) {
                        TroubleshootingItem(
                            question: "Widget shows 'Open GoatApp to sync facts'",
                            answer: "Open the app to sync facts to widgets. Facts will appear automatically."
                        )
                        
                        TroubleshootingItem(
                            question: "Widget not updating",
                            answer: "Widgets update automatically. Try refreshing using the 'Refresh All Widgets' button above, or remove and re-add the widget."
                        )
                        
                        TroubleshootingItem(
                            question: "Can't find GoatApp in widget gallery",
                            answer: "Make sure the app is installed and you're searching for 'GoatApp'. Try restarting your device if it still doesn't appear."
                        )
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                
                Spacer(minLength: 32)
            }
            .padding(.vertical, 16)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("Widgets Refreshed", isPresented: $showingRefreshAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(refreshSuccess ? "All widgets have been refreshed with the latest facts!" : "Failed to refresh widgets. Please try again.")
        }
    }
    
    // MARK: - Actions
    
    private func refreshAllWidgets() {
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        refreshSuccess = true
        showingRefreshAlert = true
        
        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        #else
        refreshSuccess = false
        showingRefreshAlert = true
        #endif
    }
    
    private func openWidgetGallery() {
        #if canImport(WidgetKit)
        if let url = URL(string: "widgetkit://") {
            UIApplication.shared.open(url)
        }
        #endif
    }
}

// MARK: - Expandable Section

struct ExpandableSection<Content: View>: View {
    let title: String
    let icon: String
    let iconColor: Color
    @Binding var isExpanded: Bool
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(iconColor)
                        .frame(width: 28)
                    
                    Text(title)
                        .font(.title2)
                        .bold()
                        .foregroundColor(Theme.buttonTextDark)
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.subheadline)
                        .foregroundColor(Theme.buttonTextDark.opacity(0.7))
                }
                .padding(.vertical, 12)
            }
            .buttonStyle(.plain)
            
            if isExpanded {
                content
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.whiteButtonBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Theme.darkGreenIcon.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Instruction Card

struct InstructionCard: View {
    let stepNumber: Int
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Step number circle
            Text("\(stepNumber)")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 36, height: 36)
                .background(
                    Circle()
                        .fill(Theme.darkGreenIcon)
                )
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(Theme.buttonTextDark)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(Theme.buttonTextDark.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Theme.whiteButtonBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Theme.darkGreenIcon.opacity(0.15), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 1)
    }
}

// MARK: - Widget Appearance Option Types

enum WidgetBackgroundStyle: String, CaseIterable, Hashable {
    case tertiary
    case quaternary
    case secondary
    case mint
    case indigo
    case teal
    
    var displayName: String {
        switch self {
        case .tertiary: return "Light Gray"
        case .quaternary: return "Subtle"
        case .secondary: return "Medium"
        case .mint: return "Mint"
        case .indigo: return "Indigo"
        case .teal: return "Teal"
        }
    }
}

enum WidgetAccentOption: String, CaseIterable, Hashable {
    case `default`
    case mint
    case blue
    case purple
    case orange
    
    var displayName: String {
        switch self {
        case .default: return "Default"
        case .mint: return "Mint"
        case .blue: return "Blue"
        case .purple: return "Purple"
        case .orange: return "Orange"
        }
    }
}

enum WidgetTextWeightOption: String, CaseIterable, Hashable {
    case regular
    case medium
    case semibold
    
    var displayName: String {
        switch self {
        case .regular: return "Regular"
        case .medium: return "Medium"
        case .semibold: return "Bold"
        }
    }
}

enum RandomFactsInterval: CaseIterable, Hashable {
    case fifteenMinutes
    case thirtyMinutes
    case oneHour
    case threeHours
    
    var seconds: TimeInterval {
        switch self {
        case .fifteenMinutes: return 900
        case .thirtyMinutes: return 1800
        case .oneHour: return 3600
        case .threeHours: return 10800
        }
    }
    
    var displayName: String {
        switch self {
        case .fifteenMinutes: return "15 min"
        case .thirtyMinutes: return "30 min"
        case .oneHour: return "1 hour"
        case .threeHours: return "3 hours"
        }
    }
    
    static func from(seconds: TimeInterval) -> RandomFactsInterval {
        switch Int(seconds) {
        case 900: return .fifteenMinutes
        case 1800: return .thirtyMinutes
        case 10800: return .threeHours
        default: return .oneHour
        }
    }
}

// MARK: - Fact of the Day Widget Card

struct FactOfDayWidgetCard: View {
    private let kind = "FactOfDayWidget"
    
    @State private var backgroundStyle: WidgetBackgroundStyle = .tertiary
    @State private var accentColor: WidgetAccentOption = .default
    @State private var showHeader: Bool = true
    @State private var textWeight: WidgetTextWeightOption = .regular
    
    var body: some View {
        WidgetCardContainer(
            title: "Fact of the Day",
            icon: "calendar"
        ) {
            WidgetAppearanceSection(
                backgroundStyle: $backgroundStyle,
                accentColor: $accentColor,
                showHeader: $showHeader,
                textWeight: $textWeight,
                onSave: saveAndReload
            )
        }
        .onAppear { loadSettings() }
    }
    
    private func loadSettings() {
        let store = WidgetDataStore.shared
        backgroundStyle = WidgetBackgroundStyle(rawValue: store.getWidgetBackgroundStyle(kind)) ?? .tertiary
        accentColor = WidgetAccentOption(rawValue: store.getWidgetAccentColor(kind)) ?? .default
        showHeader = store.getWidgetShowHeader(kind)
        textWeight = WidgetTextWeightOption(rawValue: store.getWidgetTextWeight(kind)) ?? .regular
    }
    
    private func saveAndReload() {
        let store = WidgetDataStore.shared
        store.saveWidgetBackgroundStyle(kind, backgroundStyle.rawValue)
        store.saveWidgetAccentColor(kind, accentColor.rawValue)
        store.saveWidgetShowHeader(kind, showHeader)
        store.saveWidgetTextWeight(kind, textWeight.rawValue)
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadTimelines(ofKind: kind)
        #endif
    }
}

// MARK: - Random Facts Widget Card

struct RandomFactsWidgetCard: View {
    private let kind = "RandomFactsWidget"
    
    @State private var selectedInterval: RandomFactsInterval = .oneHour
    @State private var backgroundStyle: WidgetBackgroundStyle = .tertiary
    @State private var accentColor: WidgetAccentOption = .default
    @State private var showHeader: Bool = true
    @State private var textWeight: WidgetTextWeightOption = .regular
    
    var body: some View {
        WidgetCardContainer(
            title: "Random Facts",
            icon: "shuffle"
        ) {
            VStack(alignment: .leading, spacing: 16) {
                WidgetIntervalSection(selectedInterval: $selectedInterval) { interval in
                    WidgetDataStore.shared.saveRandomFactsInterval(interval.seconds)
                    #if canImport(WidgetKit)
                    WidgetCenter.shared.reloadTimelines(ofKind: kind)
                    #endif
                }
                
                WidgetAppearanceSection(
                    backgroundStyle: $backgroundStyle,
                    accentColor: $accentColor,
                    showHeader: $showHeader,
                    textWeight: $textWeight,
                    onSave: saveAndReload
                )
            }
        }
        .onAppear { loadSettings() }
    }
    
    private func loadSettings() {
        let store = WidgetDataStore.shared
        selectedInterval = RandomFactsInterval.from(seconds: store.getRandomFactsInterval())
        backgroundStyle = WidgetBackgroundStyle(rawValue: store.getWidgetBackgroundStyle(kind)) ?? .tertiary
        accentColor = WidgetAccentOption(rawValue: store.getWidgetAccentColor(kind)) ?? .default
        showHeader = store.getWidgetShowHeader(kind)
        textWeight = WidgetTextWeightOption(rawValue: store.getWidgetTextWeight(kind)) ?? .regular
    }
    
    private func saveAndReload() {
        let store = WidgetDataStore.shared
        store.saveWidgetBackgroundStyle(kind, backgroundStyle.rawValue)
        store.saveWidgetAccentColor(kind, accentColor.rawValue)
        store.saveWidgetShowHeader(kind, showHeader)
        store.saveWidgetTextWeight(kind, textWeight.rawValue)
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadTimelines(ofKind: kind)
        #endif
    }
}

// MARK: - Widget Card Container

struct WidgetCardContainer<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(Theme.darkGreenIcon)
                    .frame(width: 28)
                
                Text(title)
                    .font(.title2)
                    .bold()
                    .foregroundColor(Theme.buttonTextDark)
            }
            
            content
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.whiteButtonBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Theme.darkGreenIcon.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Widget Interval Section

struct WidgetIntervalSection: View {
    @Binding var selectedInterval: RandomFactsInterval
    let onIntervalChange: (RandomFactsInterval) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Update interval")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(Theme.buttonTextDark)
            
            HStack(spacing: 8) {
                ForEach(RandomFactsInterval.allCases, id: \.self) { interval in
                    Button {
                        selectedInterval = interval
                        onIntervalChange(interval)
                    } label: {
                        Text(interval.displayName)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(selectedInterval == interval ? .white : Theme.buttonTextDark)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(selectedInterval == interval ? Theme.darkGreenIcon : Color(red: 0.95, green: 0.98, blue: 0.96))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

// MARK: - Widget Appearance Section

struct WidgetAppearanceSection: View {
    @Binding var backgroundStyle: WidgetBackgroundStyle
    @Binding var accentColor: WidgetAccentOption
    @Binding var showHeader: Bool
    @Binding var textWeight: WidgetTextWeightOption
    let onSave: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Appearance")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(Theme.buttonTextDark)
            
            VStack(alignment: .leading, spacing: 10) {
                LabeledOptionRow(label: "Background") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(WidgetBackgroundStyle.allCases, id: \.self) { style in
                                OptionPill(
                                    title: style.displayName,
                                    isSelected: backgroundStyle == style
                                ) {
                                    backgroundStyle = style
                                    onSave()
                                }
                            }
                        }
                    }
                }
                
                LabeledOptionRow(label: "Accent color") {
                    HStack(spacing: 8) {
                        ForEach(WidgetAccentOption.allCases, id: \.self) { option in
                            OptionPill(
                                title: option.displayName,
                                isSelected: accentColor == option
                            ) {
                                accentColor = option
                                onSave()
                            }
                        }
                    }
                }
                
                LabeledOptionRow(label: "Text style") {
                    HStack(spacing: 8) {
                        ForEach(WidgetTextWeightOption.allCases, id: \.self) { option in
                            OptionPill(
                                title: option.displayName,
                                isSelected: textWeight == option
                            ) {
                                textWeight = option
                                onSave()
                            }
                        }
                    }
                }
                
                Toggle(isOn: Binding(
                    get: { showHeader },
                    set: { showHeader = $0; onSave() }
                )) {
                    Text("Show header")
                        .font(.subheadline)
                        .foregroundColor(Theme.buttonTextDark)
                }
                .tint(Theme.darkGreenIcon)
            }
        }
    }
}

struct LabeledOptionRow<Content: View>: View {
    let label: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundColor(Theme.darkGreenBody)
            content
        }
    }
}

struct OptionPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(isSelected ? .white : Theme.buttonTextDark)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(isSelected ? Theme.darkGreenIcon : Color(red: 0.95, green: 0.98, blue: 0.96))
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Widget Types Info Card

struct WidgetTypesInfoCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Available Widgets")
                .font(.headline)
                .foregroundColor(Theme.buttonTextDark)
            
            VStack(alignment: .leading, spacing: 8) {
                WidgetTypeRow(
                    name: "Fact of the Day",
                    description: "A new fact every day with countdown timer",
                    icon: "calendar"
                )
                
                WidgetTypeRow(
                    name: "Random Facts",
                    description: "Random facts that update at your chosen interval",
                    icon: "shuffle"
                )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.whiteButtonBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Theme.darkGreenIcon.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

struct WidgetTypeRow: View {
    let name: String
    let description: String
    let icon: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(Theme.darkGreenIcon)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.buttonTextDark)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(Theme.buttonTextDark.opacity(0.8))
            }
        }
    }
}

// MARK: - Action Button

struct ActionButton: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(color.opacity(0.15))
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(Theme.buttonTextDark)
                    
                    Text(description)
                        .font(.caption)
                        .foregroundColor(Theme.buttonTextDark.opacity(0.8))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(Theme.buttonTextDark.opacity(0.7))
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Theme.whiteButtonBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Theme.darkGreenIcon.opacity(0.15), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 1)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Troubleshooting Item

struct TroubleshootingItem: View {
    let question: String
    let answer: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "questionmark.circle.fill")
                    .font(.subheadline)
                    .foregroundColor(Theme.darkGreenIcon)
                
                Text(question)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.buttonTextDark)
            }
            
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.subheadline)
                    .foregroundColor(Theme.darkGreenIcon)
                
                Text(answer)
                    .font(.caption)
                    .foregroundColor(Theme.buttonTextDark.opacity(0.8))
            }
            .padding(.leading, 24)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Theme.whiteButtonBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Theme.darkGreenIcon.opacity(0.15), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 1)
    }
}

#Preview {
    NavigationStack {
        WidgetsView()
            .environmentObject(Router())
            .environmentObject(AppState())
    }
}

