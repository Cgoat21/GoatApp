//
//  NotificationNames.swift
//  GoatApp
//
//  Custom notification names used throughout the app
//

import Foundation

extension Notification.Name {
    /// Notification posted when a fact should be shared
    static let requestShareFact = Notification.Name("requestShareFact")
    
    /// Notification posted when a fact should be saved to a collection
    static let requestSaveFact = Notification.Name("requestSaveFact")
    
    /// Notification posted when a fact should be shown/displayed
    static let requestShowFact = Notification.Name("requestShowFact")
    
    /// Notification posted when the current fact should be set
    static let setCurrentFact = Notification.Name("SetCurrentFact")
    
    /// Notification posted when facts should be reloaded
    static let reloadFacts = Notification.Name("ReloadFacts")
    
    /// Notification posted when facts have finished loading
    static let factsLoaded = Notification.Name("factsLoaded")
}

