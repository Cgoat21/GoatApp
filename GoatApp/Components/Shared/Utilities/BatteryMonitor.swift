//
//  BatteryMonitor.swift
//  GoatApp
//
//  Battery level monitoring utility
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

enum BatteryMonitor {
    #if canImport(UIKit)
    private static var isMonitoringEnabled = false
    
    /// Enables battery monitoring
    static func enableMonitoring() {
        guard !isMonitoringEnabled else { return }
        UIDevice.current.isBatteryMonitoringEnabled = true
        isMonitoringEnabled = true
    }
    
    /// Gets the current battery level (0.0 to 1.0)
    /// - Returns: Battery level as a Double between 0.0 and 1.0, or -1.0 if unavailable
    static func getBatteryLevel() -> Double {
        guard UIDevice.current.isBatteryMonitoringEnabled else {
            return -1.0
        }
        let level = UIDevice.current.batteryLevel
        return level >= 0 ? Double(level) : -1.0
    }
    
    /// Gets the battery state
    /// - Returns: Battery state string (e.g., "Charging", "Full", "Unplugged")
    static func getBatteryState() -> String {
        guard UIDevice.current.isBatteryMonitoringEnabled else {
            return "Unknown"
        }
        switch UIDevice.current.batteryState {
        case .unknown:
            return "Unknown"
        case .unplugged:
            return "Unplugged"
        case .charging:
            return "Charging"
        case .full:
            return "Full"
        @unknown default:
            return "Unknown"
        }
    }
    #else
    /// Enables battery monitoring (no-op on non-UIKit platforms)
    static func enableMonitoring() {
        // No-op for macOS, watchOS, etc.
    }
    
    /// Gets the current battery level (not available on non-UIKit platforms)
    /// - Returns: -1.0 to indicate unavailable
    static func getBatteryLevel() -> Double {
        return -1.0
    }
    
    /// Gets the battery state (not available on non-UIKit platforms)
    /// - Returns: "Unavailable"
    static func getBatteryState() -> String {
        return "Unavailable"
    }
    #endif
}

