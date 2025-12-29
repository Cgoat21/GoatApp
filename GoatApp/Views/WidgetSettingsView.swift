//
//  WidgetSettingsView.swift
//  GoatApp
//
//  Widget settings and configuration
//

import SwiftUI
import WidgetKit

struct WidgetSettingsView: View {
    @EnvironmentObject var settingsManager: SettingsManager
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Update Interval")) {
                    Picker("Interval", selection: $settingsManager.updateInterval) {
                        Text("15 minutes").tag(UpdateInterval.fifteenMinutes)
                        Text("30 minutes").tag(UpdateInterval.thirtyMinutes)
                        Text("1 hour").tag(UpdateInterval.oneHour)
                        Text("3 hours").tag(UpdateInterval.threeHours)
                        Text("Daily").tag(UpdateInterval.daily)
                    }
                    .onChange(of: settingsManager.updateInterval) {
                        settingsManager.saveSettings()
                        WidgetCenter.shared.reloadAllTimelines()
                    }
                }
                
                Section(header: Text("Fact Mode")) {
                    Picker("Mode", selection: $settingsManager.factMode) {
                        Text("Random").tag(FactMode.random)
                        Text("Favorites Only").tag(FactMode.favoritesOnly)
                        Text("Mixed").tag(FactMode.mixed)
                    }
                    .onChange(of: settingsManager.factMode) {
                        settingsManager.saveSettings()
                        WidgetCenter.shared.reloadAllTimelines()
                    }
                }
                
                Section(header: Text("Widget Display")) {
                    Toggle("Show Year Progress", isOn: $settingsManager.showYearProgress)
                        .onChange(of: settingsManager.showYearProgress) {
                            settingsManager.saveSettings()
                            WidgetCenter.shared.reloadAllTimelines()
                        }
                    
                    Toggle("Show Battery Percentage", isOn: $settingsManager.showBattery)
                        .onChange(of: settingsManager.showBattery) {
                            settingsManager.saveSettings()
                            WidgetCenter.shared.reloadAllTimelines()
                        }
                }
                
                Section {
                    Button(action: {
                        WidgetCenter.shared.reloadAllTimelines()
                    }) {
                        HStack {
                            Spacer()
                            Text("Reload Widget")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Widget Settings")
        }
    }
}

#Preview {
    WidgetSettingsView()
        .environmentObject(SettingsManager.shared)
}

