//
//  BatteryMonitor.swift
//  GoatApp
//
//  Monitors and persists battery level
//

import UIKit

struct BatteryMonitor {
    private static let appGroupIdentifier = "group.com.carson.goatapp"
    private static let batteryKey = "battery_level"
    
    static func enableMonitoring() {
        UIDevice.current.isBatteryMonitoringEnabled = true
    }
    
    static func getBatteryLevel() -> Double {
        enableMonitoring()
        let level = UIDevice.current.batteryLevel
        saveBatteryLevel(level)
        return Double(level)
    }
    
    static func saveBatteryLevel(_ level: Float) {
        guard let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier) else { return }
        sharedDefaults.set(Double(level), forKey: batteryKey)
    }
    
    static func getSavedBatteryLevel() -> Double {
        guard let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier) else {
            return 0.75 // Default
        }
        return sharedDefaults.double(forKey: batteryKey)
    }
}

