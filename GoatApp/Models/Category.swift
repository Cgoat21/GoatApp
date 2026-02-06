import Foundation

/// Category model for the categories screen
struct NewCategory: Identifiable, Hashable {
    let id: String
    let title: String
    let illustrationName: String
    let isLocked: Bool
    var isSelected: Bool
    
    init(id: String, title: String, illustrationName: String, isLocked: Bool = false, isSelected: Bool = false) {
        self.id = id
        self.title = title
        self.illustrationName = illustrationName
        self.isLocked = isLocked
        self.isSelected = isSelected
    }
}

/// Topic row model for explore topics screen
struct NewTopicRow: Identifiable, Hashable {
    let id: String
    let title: String
    let isLocked: Bool
    let iconName: String?
    
    init(id: String, title: String, isLocked: Bool = false, iconName: String? = nil) {
        self.id = id
        self.title = title
        self.isLocked = isLocked
        self.iconName = iconName
    }
}

