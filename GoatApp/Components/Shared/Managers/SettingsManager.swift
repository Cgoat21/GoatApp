//
//  SettingsManager.swift
//  GoatApp
//
//  Manages widget settings
//

import Foundation
import Combine

class SettingsManager: ObservableObject {
    static let shared = SettingsManager()
    
    @Published var updateInterval: UpdateInterval = .oneHour
    @Published var factMode: FactMode = .random
    @Published var showYearProgress: Bool = true
    @Published var showBattery: Bool = true
    
    private let appGroupIdentifier = "group.com.carson.goatapp"
    private let settingsKey = "widget_settings"
    
    private init() {
        loadSettings()
    }
    
    func loadSettings() {
        guard let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier),
              let data = sharedDefaults.data(forKey: settingsKey),
              let settings = try? JSONDecoder().decode(WidgetSettings.self, from: data) else {
            return
        }
        
        updateInterval = settings.updateInterval
        factMode = settings.factMode
        showYearProgress = settings.showYearProgress
        showBattery = settings.showBattery
    }
    
    func saveSettings() {
        let settings = WidgetSettings(
            updateInterval: updateInterval,
            factMode: factMode,
            showYearProgress: showYearProgress,
            showBattery: showBattery
        )
        
        guard let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier),
              let data = try? JSONEncoder().encode(settings) else {
            return
        }
        
        sharedDefaults.set(data, forKey: settingsKey)
    }
}

struct WidgetSettings: Codable {
    var updateInterval: UpdateInterval
    var factMode: FactMode
    var showYearProgress: Bool
    var showBattery: Bool
}

