import Foundation
import SwiftUI
import Combine

public final class Router: ObservableObject {
    @Published public var path: [Route] = []
    @Published public var showPremiumSheet: Bool = false
    
    public func push(_ route: Route) {
        if route == .premium {
            showPremiumSheet = true
        } else {
            path.append(route)
        }
    }
    
    public func pop() { _ = path.popLast() }
    public func popToRoot() { path.removeAll() }
    
    public init() {}
}
