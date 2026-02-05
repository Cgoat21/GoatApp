//  SharedStorage.swift
//  GoatApp
//
//  Shared storage helper for communicating with widgets (stubbed for app-only builds).

import Foundation

enum SharedStorage {
    static func saveSelectedInterests(_ interests: Set<String>) {
        // In a full app+widget setup, write to an app group UserDefaults.
        // For now, keep it simple to avoid requiring entitlements.
        UserDefaults.standard.set(Array(interests), forKey: "shared_selected_interests")
    }
}
