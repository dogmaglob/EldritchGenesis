import EldritchCore
import EldritchCoreTestSupport
import EldritchDataTestSupport
import SwiftData
import Testing
@testable import EldritchData

@MainActor
@Suite struct GamePersistenceTests {
    @Test func insertSaveFetch() throws {
        let game = Game.test()
        let container = try ModelContainer.test(inserting: game)
        let reader = ModelContext(container)

        let fetched = try reader.fetch(FetchDescriptor<Game>())
        let loaded = try #require(fetched.first)
        #expect(fetched.count == 1)
        #expect(loaded.ancientOneID == game.ancientOneID)
        #expect(loaded.startedAt == game.startedAt)
        #expect(loaded.lineup.map(\.investigatorID) == game.lineup.map(\.investigatorID))
        #expect(loaded.lineup.map(\.seat) == [0, 1, 2])
        #expect(loaded.appearances?.count == 3)

        // appearances point back to game
        let appearances = try reader.fetch(FetchDescriptor<Appearance>())
        for appearance in appearances {
            #expect(appearance.game?.persistentModelID == game.persistentModelID)
        }
        #expect(appearances.count == 3)

        // deleting game cascades to appearances
        container.mainContext.delete(game)
        try container.mainContext.save()
        #expect(try reader.fetch(FetchDescriptor<Game>()).count == 0)
        #expect(try reader.fetch(FetchDescriptor<Appearance>()).count == 0)
    }

    @Test func unknownOutcomeOrLossReason() throws {
        let game = Game.test()
        game.outcomeRaw = "moral-victory"
        game.lossReasonRaw = "nuclear-war"
        let container = try ModelContainer.test(inserting: game)

        let fetched = try container.fetchGamesFromFreshContext()
        let loaded = try #require(fetched.first)
        #expect(loaded.outcome == nil)
        #expect(loaded.outcomeRaw == "moral-victory")
        #expect(loaded.lossReason == nil)
        #expect(loaded.lossReasonRaw == "nuclear-war")
    }
}
