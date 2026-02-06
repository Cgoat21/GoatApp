//
//  WidgetFact.swift
//  GoatApp
//
//  Simple fact model for widget sharing via App Group
//

import Foundation

/// Simple fact model for widget data sharing
struct WidgetFact: Codable, Identifiable {
    let id: String
    let text: String
    let category: String?
    
    init(id: String, text: String, category: String? = nil) {
        self.id = id
        self.text = text
        self.category = category
    }
}

