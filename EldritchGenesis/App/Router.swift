import EldritchCore
import Observation
import SwiftData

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

    var gamesSelection: PersistentIdentifier?

    func open(gameID: PersistentIdentifier) {
        gamesSelection = gameID
        selectedTab = .games
    }
}
