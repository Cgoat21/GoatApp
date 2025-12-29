import Foundation
import SwiftUI
import Combine

public final class Router: ObservableObject {
    @Published public var path: [Route] = []

    public func push(_ route: Route) { path.append(route) }
    public func pop() { _ = path.popLast() }
    public func popToRoot() { path.removeAll() }
    
    public init() {}
}
