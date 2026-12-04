import EldritchCore
import EldritchCoreTestSupport
import SwiftData
import Testing
@testable import EldritchData

@MainActor
@Suite struct GamePersistenceTests {
    private func makeGame() -> Game {
        let setup = Setup(ancientOneID: AncientOne.cthulhu().id,
                          investigatorIDs: [
                            Investigator.dickTracy().id,
                            Investigator.greenHornet().id,
                            Investigator.sherlock().id
                          ])
        return Game(setup: setup)
    }

    @Test func insertSaveFetch() throws {
        let container = try EldritchDataStore.makeContainer(inMemory: true)
        let game = makeGame()
        container.mainContext.insert(game)
        try container.mainContext.save()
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
        let container = try EldritchDataStore.makeContainer(inMemory: true)
        let game = makeGame()
        game.outcomeRaw = "moral-victory"
        game.lossReasonRaw = "nuclear-war"
        container.mainContext.insert(game)
        try container.mainContext.save()
        let reader = ModelContext(container)

        let fetched = try reader.fetch(FetchDescriptor<Game>())
        let loaded = try #require(fetched.first)
        #expect(loaded.outcome == nil)
        #expect(loaded.outcomeRaw == "moral-victory")
        #expect(loaded.lossReason == nil)
        #expect(loaded.lossReasonRaw == "nuclear-war")
    }
}
