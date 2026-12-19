import EldritchCore
import EldritchCoreTestSupport
import EldritchData
import SwiftData

extension Game {
    public static func test(outcome: Outcome = .inProgress,
                            investigators: [Investigator] = [.dickTracy(), .greenHornet(), .sherlock()]) -> Game {
        let game = Game(setup: .test(investigators: investigators))
        game.outcomeRaw = outcome.rawValue
        return game
    }
}

extension ModelContainer {
    @MainActor
    public static func test(inserting games: Game...) throws -> ModelContainer {
        let container = try EldritchDataStore.makeContainer(inMemory: true)
        for game in games {
            container.mainContext.insert(game)
        }
        try container.mainContext.save()
        return container
    }

    public func fetchGamesFromFreshContext() throws -> [Game] {
        try ModelContext(self).fetch(FetchDescriptor<Game>())
    }
}
