//  BatteryMonitor.swift
//  GoatApp
//
//  Simple battery monitor stub. Real implementation would use UIDevice on iOS.

import Foundation
#if canImport(UIKit)
import UIKit
#endif

enum BatteryMonitor {
    static func enableMonitoring() {
        #if canImport(UIKit)
        UIDevice.current.isBatteryMonitoringEnabled = true
        #endif
    }
    
    static func getBatteryLevel() -> Float {
        #if canImport(UIKit)
        return UIDevice.current.batteryLevel
        #else
        return -1.0
        #endif
    }
}
