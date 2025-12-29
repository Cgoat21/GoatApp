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
    case appIcon
    case addMyFact
    case editMyFact(id: String)
    case reminders
    case widgetsHomeInfo
    case widgetsLockInfo
}
