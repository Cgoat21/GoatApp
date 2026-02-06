import Foundation
import SwiftUI
import Combine

final class SettingsStore: ObservableObject {
    enum TextSize: String, CaseIterable, Identifiable {
        case small, `default`, large
        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .small: return "Small"
            case .default: return "Default"
            case .large: return "Large"
            }
        }

        var homeFontSize: CGFloat {
            switch self {
            case .small: return 28
            case .default: return 34
            case .large: return 40
            }
        }
        
        var scale: Double {
            switch self {
            case .small: return 0.85
            case .default: return 1.0
            case .large: return 1.25
            }
        }
    }

    // MARK: - Persisted values
    @Published var showSourceLabels: Bool { didSet { save() } }
    @Published var hapticsEnabled: Bool { didSet { save() } }
    @Published var autoLikeOnDoubleTap: Bool { didSet { save() } }
    @Published var textSize: TextSize { didSet { save() } }

    @Published var dailyReminderEnabled: Bool { didSet { save() } }
    @Published var reminderHour: Int { didSet { save() } }
    @Published var reminderMinute: Int { didSet { save() } }

    @Published var includeBackgroundWhenSharing: Bool { didSet { save() } }
    @Published var showWatermarkOnShare: Bool { didSet { save() } }
    @Published var verticalPullAnimation: Bool { didSet { save() } }
    @Published var textOutlineEnabled: Bool { didSet { save() } }

    private let defaults = UserDefaults.standard

    init() {
        self.showSourceLabels = defaults.object(forKey: Keys.showSourceLabels) as? Bool ?? true
        self.hapticsEnabled = defaults.object(forKey: Keys.hapticsEnabled) as? Bool ?? true
        // Default ON for a more delightful, TikTok-like interaction.
        self.autoLikeOnDoubleTap = defaults.object(forKey: Keys.autoLikeOnDoubleTap) as? Bool ?? true

        let rawSize = defaults.string(forKey: Keys.textSize) ?? TextSize.default.rawValue
        self.textSize = TextSize(rawValue: rawSize) ?? .default

        self.dailyReminderEnabled = defaults.object(forKey: Keys.dailyReminderEnabled) as? Bool ?? false
        self.reminderHour = defaults.object(forKey: Keys.reminderHour) as? Int ?? 9
        self.reminderMinute = defaults.object(forKey: Keys.reminderMinute) as? Int ?? 0

        self.includeBackgroundWhenSharing = defaults.object(forKey: Keys.includeBackgroundWhenSharing) as? Bool ?? true
        self.showWatermarkOnShare = defaults.object(forKey: Keys.showWatermarkOnShare) as? Bool ?? false
        self.verticalPullAnimation = defaults.object(forKey: Keys.verticalPullAnimation) as? Bool ?? true
        self.textOutlineEnabled = defaults.object(forKey: Keys.textOutlineEnabled) as? Bool ?? true
    }
    
    /// Syncs showSourceLabels and hapticsEnabled from AppState
    /// Call this after AppState is initialized
    @MainActor
    func syncFromAppState(_ appState: AppState) {
        self.showSourceLabels = appState.showSourceLabels
        self.hapticsEnabled = appState.hapticsEnabled
        // Also sync text size scale
        if appState.textSizeScale <= 0.9 {
            self.textSize = .small
        } else if appState.textSizeScale >= 1.15 {
            self.textSize = .large
        } else {
            self.textSize = .default
        }
    }

    private func save() {
        defaults.set(showSourceLabels, forKey: Keys.showSourceLabels)
        defaults.set(hapticsEnabled, forKey: Keys.hapticsEnabled)
        defaults.set(autoLikeOnDoubleTap, forKey: Keys.autoLikeOnDoubleTap)
        defaults.set(textSize.rawValue, forKey: Keys.textSize)

        defaults.set(dailyReminderEnabled, forKey: Keys.dailyReminderEnabled)
        defaults.set(reminderHour, forKey: Keys.reminderHour)
        defaults.set(reminderMinute, forKey: Keys.reminderMinute)

        defaults.set(includeBackgroundWhenSharing, forKey: Keys.includeBackgroundWhenSharing)
        defaults.set(showWatermarkOnShare, forKey: Keys.showWatermarkOnShare)
        defaults.set(verticalPullAnimation, forKey: Keys.verticalPullAnimation)
        defaults.set(textOutlineEnabled, forKey: Keys.textOutlineEnabled)
    }

    private enum Keys {
        static let showSourceLabels = "showSourceLabels"
        static let hapticsEnabled = "hapticsEnabled"
        static let autoLikeOnDoubleTap = "autoLikeOnDoubleTap"
        static let textSize = "textSize"

        static let dailyReminderEnabled = "dailyReminderEnabled"
        static let reminderHour = "reminderHour"
        static let reminderMinute = "reminderMinute"

        static let includeBackgroundWhenSharing = "includeBackgroundWhenSharing"
        static let showWatermarkOnShare = "showWatermarkOnShare"
        static let verticalPullAnimation = "verticalPullAnimation"
        static let textOutlineEnabled = "textOutlineEnabled"
    }
}
