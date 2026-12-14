import EldritchCore
import EldritchCoreTestSupport
import EldritchData
import SwiftData
import Testing
@testable import EldritchGenesis

@MainActor
@Suite struct GameListModelTests {
    private func makeGame(outcome: Outcome) -> Game {
        let setup = Setup(ancientOneID: AncientOne.cthulhu().id,
                          investigatorIDs: [
                            Investigator.dickTracy().id,
                            Investigator.greenHornet().id,
                            Investigator.sherlock().id
                          ])
        let game = Game(setup: setup)
        game.outcomeRaw = outcome.rawValue
        return game
    }

    @Test func noSections() {
        #expect(GameListModel.sections(games: []) == [])
    }

    @Test func onlyInProgress() throws {
        let game = makeGame(outcome: .inProgress)
        let sections = GameListModel.sections(games: [game])
        let inProgress = try #require(sections.first)
        #expect(sections.count == 1)
        #expect(inProgress.id == .inProgress)
        #expect(inProgress.games.first == game)
    }

    @Test func onlyFinished() throws {
        let game = makeGame(outcome: .won)
        let sections = GameListModel.sections(games: [game])
        let finished = try #require(sections.first)
        #expect(sections.count == 1)
        #expect(finished.id == .finished)
        #expect(finished.games.first == game)
    }

    @Test func inProgressFirst() throws {
        let inProgressGame = makeGame(outcome: .inProgress)
        let wonGame = makeGame(outcome: .won)
        let sections = GameListModel.sections(games: [wonGame, inProgressGame])

        try #require(sections.count == 2)

        let inProgress = sections[0]
        #expect(inProgress.id == .inProgress)
        try #require(inProgress.games.count == 1)
        #expect(inProgress.games.first == inProgressGame)

        let finished = sections[1]
        #expect(finished.id == .finished)
        try #require(finished.games.count == 1)
        #expect(finished.games.first == wonGame)
    }

    @Test func preservesOrder() throws {
        let gameOne = makeGame(outcome: .inProgress)
        gameOne.notes = "Game One"
        let gameTwo = makeGame(outcome: .inProgress)
        gameTwo.notes = "Game Two"
        let won = makeGame(outcome: .won)
        let lost = makeGame(outcome: .lost)
        let abandoned = makeGame(outcome: .abandoned)
        let unknown = makeGame(outcome: .inProgress)
        unknown.outcomeRaw = "yaba daba do"
        let sections = GameListModel.sections(games: [gameOne, gameTwo, won, lost, abandoned, unknown])

        try #require(sections.count == 2)

        let inProgress = sections[0]
        #expect(inProgress.id == .inProgress)
        try #require(inProgress.games.count == 2)
        #expect(inProgress.games[0] == gameOne)
        #expect(inProgress.games[1] == gameTwo)

        let finished = sections[1]
        #expect(finished.id == .finished)
        try #require(finished.games.count == 4)
        #expect(finished.games[0] == won)
        #expect(finished.games[1] == lost)
        #expect(finished.games[2] == abandoned)
        #expect(finished.games[3] == unknown)
    }

    @Test func cancelDelete() throws {
        let model = GameListModel()
        let game = makeGame(outcome: .inProgress)
        let container = try EldritchDataStore.makeContainer(inMemory: true)
        container.mainContext.insert(game)
        try container.mainContext.save()

        model.requestDelete(game: game)

        model.cancelDelete()
        #expect(model.gamePendingDeletion == nil)
        #expect(!model.isConfirmingDelete)

        try container.mainContext.save()
        let reader = ModelContext(container)
        let fetched = try reader.fetch(FetchDescriptor<Game>())
        #expect(fetched.count == 1)
    }

    @Test func confirmDelete() throws {
        let model = GameListModel()
        let game = makeGame(outcome: .inProgress)
        let container = try EldritchDataStore.makeContainer(inMemory: true)
        container.mainContext.insert(game)
        try container.mainContext.save()

        model.requestDelete(game: game)
        #expect(model.gamePendingDeletion == game)
        #expect(model.isConfirmingDelete)

        model.confirmDelete(context: container.mainContext)
        #expect(model.gamePendingDeletion == nil)
        #expect(!model.isConfirmingDelete)

        let reader = ModelContext(container)
        let fetched = try reader.fetch(FetchDescriptor<Game>())
        #expect(fetched.count == 0)
    }
}

