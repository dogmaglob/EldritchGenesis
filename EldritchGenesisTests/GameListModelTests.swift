import EldritchCore
import EldritchCoreTestSupport
import EldritchData
import EldritchDataTestSupport
import SwiftData
import Testing
@testable import EldritchGenesis

@MainActor
@Suite struct GameListModelTests {
    @Test func noSections() {
        #expect(GameListModel.sections(games: []) == [])
    }

    @Test func onlyInProgress() throws {
        let game = Game.test(outcome: .inProgress)
        let sections = GameListModel.sections(games: [game])
        let inProgress = try #require(sections.first)
        #expect(sections.count == 1)
        #expect(inProgress.id == .inProgress)
        #expect(inProgress.games.first == game)
    }

    @Test func onlyFinished() throws {
        let game = Game.test(outcome: .won)
        let sections = GameListModel.sections(games: [game])
        let finished = try #require(sections.first)
        #expect(sections.count == 1)
        #expect(finished.id == .finished)
        #expect(finished.games.first == game)
    }

    @Test func inProgressFirst() throws {
        let inProgressGame = Game.test(outcome: .inProgress)
        let wonGame = Game.test(outcome: .won)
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
        let gameOne = Game.test(outcome: .inProgress)
        gameOne.notes = "Game One"
        let gameTwo = Game.test(outcome: .inProgress)
        gameTwo.notes = "Game Two"
        let won = Game.test(outcome: .won)
        let lost = Game.test(outcome: .lost)
        let abandoned = Game.test(outcome: .abandoned)
        let unknown = Game.test(outcome: .inProgress)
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
        let game = Game.test(outcome: .inProgress)
        let container = try ModelContainer.test(inserting: game)

        model.requestDelete(game: game)

        model.cancelDelete()
        #expect(model.gamePendingDeletion == nil)
        #expect(!model.isConfirmingDelete)

        try container.mainContext.save()
        let fetched = try container.fetchGamesFromFreshContext()
        #expect(fetched.count == 1)
    }

    @Test func confirmDelete() throws {
        let model = GameListModel()
        let game = Game.test(outcome: .inProgress)
        let container = try ModelContainer.test(inserting: game)

        model.requestDelete(game: game)
        #expect(model.gamePendingDeletion == game)
        #expect(model.isConfirmingDelete)

        model.confirmDelete(context: container.mainContext)
        #expect(model.gamePendingDeletion == nil)
        #expect(!model.isConfirmingDelete)
        #expect(!model.showDeleteError)

        let fetched = try container.fetchGamesFromFreshContext()
        #expect(fetched.count == 0)
    }

    @Test func confirmDeleteGameFailureRollsBack() throws {
        struct DeleteFailure: Error { }

        let model = GameListModel()
        let game = Game.test(outcome: .inProgress)
        let container = try ModelContainer.test(inserting: game)
        model.requestDelete(game: game)
        model.confirmDelete(context: container.mainContext) { _ in throw DeleteFailure() }

        #expect(model.showDeleteError == true)
        #expect(!container.mainContext.hasChanges)
        #expect(!game.isDeleted)
        #expect(model.gamePendingDeletion == nil)
    }
}

