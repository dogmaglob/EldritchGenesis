import EldritchCore
import Observation
import SwiftData
import SwiftUI

@MainActor
@Observable
final class Router {
    var selectedTab: AppTab = .newGame

    var pendingSetup: Setup?

    func handOff(setup: Setup) {
        pendingSetup = setup
        selectedTab = .newGame
    }

    func consumePendingSetup() -> Setup? {
        let value = pendingSetup
        pendingSetup = nil
        return value
    }

    var gamesPath = NavigationPath()

    func open(gameID: PersistentIdentifier) {
        selectedTab = .games
        gamesPath = NavigationPath([gameID])
    }
}
