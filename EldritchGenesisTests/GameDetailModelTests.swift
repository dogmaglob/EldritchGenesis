import EldritchCore
import EldritchCoreTestSupport
import EldritchData
import Foundation
import Testing
@testable import EldritchGenesis

@MainActor
@Suite struct GameDetailModelTests {
    private func makeGame(outcome: Outcome = .inProgress) -> Game {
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

    private func makeModel(for game: Game) -> GameDetailModel {
        GameDetailModel(game: game, catalog: .test())
    }

    @Test func lineup() {
        let model = makeModel(for: makeGame())
        #expect(model.lineup.count == 3)
        #expect(model.lineup.map(\.seat) == model.lineup.map(\.seat).sorted())
    }

    @Test func knownOutcomes() {
        let model = makeModel(for: makeGame(outcome: .won))
        #expect(model.outcomeOptions.count == Outcome.allCases.count)
        #expect(model.outcomeOptions.map(\.raw) == Outcome.allCases.map(\.rawValue))
    }

    @Test func unknownOutcome() throws {
        let game = makeGame()
        game.outcomeRaw = "forfeited"
        let options = makeModel(for: game).outcomeOptions

        try #require(options.count == Outcome.allCases.count + 1)
        let extra = try #require(options.last)
        #expect(extra.raw == "forfeited")
        #expect(extra.label == String(localized: .unknown))
    }

    @Test func noLossReason() {
        let game = makeGame(outcome: .lost)
        game.lossReasonRaw = nil
        let options = makeModel(for: game).lossReasonOptions
        #expect(options.count == LossReason.allCases.count)
    }

    @Test func knownLossReason() {
        let game = makeGame(outcome: .lost)
        game.lossReasonRaw = LossReason.emptyMythosDeck.rawValue
        let options = makeModel(for: game).lossReasonOptions
        #expect(options.count == LossReason.allCases.count)
    }

    @Test func unknownLossReason() throws {
        let game = makeGame(outcome: .lost)
        game.lossReasonRaw = "cosmic-boredom"
        let options = makeModel(for: game).lossReasonOptions

        try #require(options.count == LossReason.allCases.count + 1)
        let extra = try #require(options.last)
        #expect(extra.raw == "cosmic-boredom")
        #expect(extra.label == String(localized: .unknown))
    }

    @Test(arguments: [Outcome.inProgress, .won, .abandoned])
    func nonLostOutcomeClearsLossReason(outcome: Outcome) {
        let game = makeGame(outcome: .lost)
        game.lossReasonRaw = LossReason.awakenedAncientOne.rawValue

        makeModel(for: game).setOutcome(outcome.rawValue)

        #expect(game.outcomeRaw == outcome.rawValue)
        #expect(game.lossReasonRaw == nil)
    }

    @Test func lostOutcomeKeepsLossReason() {
        let game = makeGame(outcome: .lost)
        game.lossReasonRaw = LossReason.awakenedAncientOne.rawValue

        makeModel(for: game).setOutcome(Outcome.lost.rawValue)

        #expect(game.lossReasonRaw == LossReason.awakenedAncientOne.rawValue)
    }
}
