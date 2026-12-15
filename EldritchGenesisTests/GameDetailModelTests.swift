import EldritchCore
import EldritchCoreTestSupport
import EldritchData
import Foundation
import SwiftData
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

    private func makeModel(for game: Game, rng: RandomNumberGenerator = SystemRandomNumberGenerator()) -> GameDetailModel {
        let ownedStore = OwnedExpansionsStore(expansionIDs: ["core", "first"], store: FakeKeyValueStore())
        ownedStore.set(owned: true, forExpansionID: "first")
        return GameDetailModel(game: game, catalog: .test(), ownedStore: ownedStore, rng: rng)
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

    @Test func replace() throws {
        let setup = Setup(ancientOneID: AncientOne.cthulhu().id,
                          investigatorIDs: [
                            Investigator.dickTracy().id,
                            Investigator.greenHornet().id
                          ])
        let game = Game(setup: setup)
        game.outcomeRaw = Outcome.inProgress.rawValue
        let rng = CounterRNG(seed: 0)
        let model = makeModel(for: game, rng: rng)

        #expect(model.lineup.first?.seat == 0)
        #expect(model.lineup.first?.name == Catalog.test().displayName(forInvestigator: Investigator.dickTracy().id))
        #expect(model.lineup.first?.replaced == [])

        model.replace(seat: 0)
        #expect(model.isConfirmingReplacement)
        #expect(model.seatPendingReplacement == 0)

        let container = try EldritchDataStore.makeContainer(inMemory: true)
        container.mainContext.insert(game)
        try container.mainContext.save()
        model.confirmReplacement(context: container.mainContext)

        try #require(model.lineup.count == 2)
        #expect(model.lineup[0].seat == 0)
        #expect(model.lineup[0].name == Catalog.test().displayName(forInvestigator: Investigator.sherlock().id))
        #expect(model.lineup[0].replaced == [Catalog.test().displayName(forInvestigator: Investigator.dickTracy().id)])
        #expect(model.lineup[1].seat == 1)
        #expect(model.lineup[1].name == Catalog.test().displayName(forInvestigator: Investigator.greenHornet().id))
        #expect(model.lineup[1].replaced == [])

        #expect(!model.isConfirmingReplacement)
        #expect(model.seatPendingReplacement == nil)

        // fetch the game from a fresh model context and check appearance persisted
        let reader = ModelContext(container)
        let persistedGame = try #require(reader.fetch(FetchDescriptor<Game>()).first)
        let newModel = makeModel(for: persistedGame, rng: rng)

        try #require(model.lineup.count == 2)
        #expect(newModel.lineup[0].seat == 0)
        #expect(newModel.lineup[0].name == Catalog.test().displayName(forInvestigator: Investigator.sherlock().id))
        #expect(newModel.lineup[0].replaced == [Catalog.test().displayName(forInvestigator: Investigator.dickTracy().id)])
        #expect(newModel.lineup[1].seat == 1)
        #expect(newModel.lineup[1].name == Catalog.test().displayName(forInvestigator: Investigator.greenHornet().id))
        #expect(newModel.lineup[1].replaced == [])
    }

    @Test func replaceTwice() throws {
        let setup = Setup(ancientOneID: AncientOne.cthulhu().id,
                          investigatorIDs: [
                            Investigator.dickTracy().id
                          ])
        let game = Game(setup: setup)
        game.outcomeRaw = Outcome.inProgress.rawValue
        let rng = CounterRNG(seed: 0)
        let model = makeModel(for: game, rng: rng)

        model.replace(seat: 0)
        let container = try EldritchDataStore.makeContainer(inMemory: true)
        container.mainContext.insert(game)
        try container.mainContext.save()
        model.confirmReplacement(context: container.mainContext)

        try #require(model.lineup.count == 1)
        #expect(model.lineup[0].seat == 0)
        #expect(model.lineup[0].name == Catalog.test().displayName(forInvestigator: Investigator.greenHornet().id))
        #expect(model.lineup[0].replaced == [Catalog.test().displayName(forInvestigator: Investigator.dickTracy().id)])

        model.replace(seat: 0)
        model.confirmReplacement(context: container.mainContext)

        try #require(model.lineup.count == 1)
        #expect(model.lineup[0].seat == 0)
        #expect(model.lineup[0].name == Catalog.test().displayName(forInvestigator: Investigator.sherlock().id))
        #expect(model.lineup[0].replaced == [Catalog.test().displayName(forInvestigator: Investigator.greenHornet().id),
                                             Catalog.test().displayName(forInvestigator: Investigator.dickTracy().id)])
    }

    @Test func replaceWithEmptyPoolIsNoOp() throws {
        let game = makeGame(outcome: .inProgress)
        let model = makeModel(for: game)
        let oldLineup = try #require(model.lineup.first)

        model.replace(seat: 0)
        let container = try EldritchDataStore.makeContainer(inMemory: true)
        container.mainContext.insert(game)
        try container.mainContext.save()
        model.confirmReplacement(context: container.mainContext)

        let newLineup = try #require(model.lineup.first)
        #expect(newLineup == oldLineup)
        #expect(!model.isConfirmingReplacement)
        #expect(model.seatPendingReplacement == nil)
    }

    @Test func cancelReplace() {
        let game = makeGame(outcome: .inProgress)
        let model = makeModel(for: game)

        model.replace(seat: 0)
        model.cancelReplacement()

        #expect(!model.isConfirmingReplacement)
        #expect(model.seatPendingReplacement == nil)
    }

    @Test func confirmReplacementWithoutCallingReplaceFirstIsNoOp() throws {
        let game = makeGame(outcome: .inProgress)
        let model = makeModel(for: game)
        let oldLineup = model.lineup

        let container = try EldritchDataStore.makeContainer(inMemory: true)
        container.mainContext.insert(game)
        try container.mainContext.save()
        model.confirmReplacement(context: container.mainContext)

        #expect(!model.isConfirmingReplacement)
        #expect(model.seatPendingReplacement == nil)
        #expect(model.lineup == oldLineup)
    }

    @Test(arguments: [
        (Outcome.inProgress, true),
        (Outcome.abandoned, false),
        (Outcome.lost, false),
        (Outcome.won, false)
    ])
    func showReplace(outcome: Outcome, showReplace: Bool) {
        let game = makeGame(outcome: outcome)
        let model = makeModel(for: game)
        #expect(model.showReplace == showReplace)
    }

    @Test func disableReplace() {
        let game = makeGame(outcome: .inProgress)
        let model = makeModel(for: game)
        #expect(!model.enableReplace)
    }

    @Test func enableReplace() {
        let setup = Setup(ancientOneID: AncientOne.cthulhu().id,
                          investigatorIDs: [
                            Investigator.dickTracy().id
                          ])
        let game = Game(setup: setup)
        game.outcomeRaw = Outcome.inProgress.rawValue
        let rng = CounterRNG(seed: 0)
        let model = makeModel(for: game, rng: rng)
        #expect(model.enableReplace)
    }
}
