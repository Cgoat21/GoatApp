import Foundation

public enum Route: Hashable {
    case home
    case generalExplore
    case topicFeed(topicID: String, subtopicID: String?)
    case themes
    case account
    case profile
    case settings
    case premium
    case likedFacts
    case myFacts
    case collections
    case recentQuotes
    case collectionDetail(id: UUID)
    case manageInterests
    case customize
    case edit
    case appIcon
    case addMyFact
    case editMyFact(id: String)
    case reminders
    case searchTopics
    case appearance
    case visualTopics
    case categories
    case exploreTopicsNew
    case widgets
    case categoryManagement
    case bulkImport
    case factVerification
    case categoryPreview(categoryID: String, categoryName: String)
    case categorySectionList(sectionTitle: String, sectionType: SectionType)
    case help
    case streakCalendar
}

public enum SectionType: String, Hashable {
    case forYou
    case trending
    case fanMade
    case freeToday // Kept for backward compatibility
    case premiumOnly // Kept for backward compatibility
}
