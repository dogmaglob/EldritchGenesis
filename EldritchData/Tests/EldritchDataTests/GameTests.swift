import EldritchCore
import EldritchCoreTestSupport
import Foundation
import Testing
@testable import EldritchData

@Suite struct GameTests {
    private func makeSetup() -> Setup {
        Setup(ancientOneID: AncientOne.cthulhu().id,
              investigatorIDs: [
                Investigator.dickTracy().id,
                Investigator.greenHornet().id,
                Investigator.sherlock().id
              ])
    }

    @Test func initWithSetup() {
        let setup = makeSetup()
        let now = Date.now
        let game = Game(setup: setup, startedAt: now)

        #expect(game.ancientOneID == setup.ancientOneID)
        #expect(game.startedAt == now)
        #expect(game.outcomeRaw == Outcome.inProgress.rawValue)
        #expect(game.lossReason == nil)
        #expect(game.notes == "")

        let lineup = game.lineup
        #expect(lineup.count == 3)
        let first = lineup[0]
        #expect(first.investigatorID == Investigator.dickTracy().id)
        #expect(first.seat == 0)
        #expect(first.sequence == 0)
        #expect(first.createdAt == now)
        let second = lineup[1]
        #expect(second.investigatorID == Investigator.greenHornet().id)
        #expect(second.seat == 1)
        #expect(second.sequence == 0)
        #expect(second.createdAt == now)
        let third = lineup[2]
        #expect(third.investigatorID == Investigator.sherlock().id)
        #expect(third.seat == 2)
        #expect(third.sequence == 0)
        #expect(third.createdAt == now)
    }

    @Test func activeAppearances() {
        let setup = makeSetup()
        let now = Date.now
        let game = Game(setup: setup, startedAt: now)

        let activeAppearances = game.activeAppearances
        #expect(activeAppearances.count == 3)
        let first = activeAppearances[0]
        #expect(first.investigatorID == Investigator.dickTracy().id)
        #expect(first.seat == 0)
        #expect(first.sequence == 0)
        #expect(first.createdAt == now)
        let second = activeAppearances[1]
        #expect(second.investigatorID == Investigator.greenHornet().id)
        #expect(second.seat == 1)
        #expect(second.sequence == 0)
        #expect(second.createdAt == now)
        let third = activeAppearances[2]
        #expect(third.investigatorID == Investigator.sherlock().id)
        #expect(third.seat == 2)
        #expect(third.sequence == 0)
        #expect(third.createdAt == now)
    }

    @Test func sequences() {
        let setup = makeSetup()
        let now = Date.now
        let game = Game(setup: setup, startedAt: now)

        // replace the first investigator
        let replaceDate = Date.now
        game.appearances?.append(Appearance(seat: 0, sequence: 1, investigatorID: "batman", createdAt: replaceDate))

        let activeAppearances = game.activeAppearances
        #expect(activeAppearances.count == 3)
        let first = activeAppearances[0]
        #expect(first.investigatorID == "batman")
        #expect(first.seat == 0)
        #expect(first.sequence == 1)
        #expect(first.createdAt == replaceDate)
        let second = activeAppearances[1]
        #expect(second.investigatorID == Investigator.greenHornet().id)
        #expect(second.seat == 1)
        #expect(second.sequence == 0)
        #expect(second.createdAt == now)
        let third = activeAppearances[2]
        #expect(third.investigatorID == Investigator.sherlock().id)
        #expect(third.seat == 2)
        #expect(third.sequence == 0)
        #expect(third.createdAt == now)
    }

    @Test func duplicateRows() {
        let setup = makeSetup()
        let now = Date.now
        let game = Game(setup: setup, startedAt: now)

        // replace the first investigator
        let firstReplaceDate = Date.now.addingTimeInterval(1)
        game.appearances?.append(Appearance(seat: 0, sequence: 1, investigatorID: "batman", createdAt: firstReplaceDate))

        // add duplicate, createdAt should break ties
        let secondReplaceDate = Date.now.addingTimeInterval(2)
        game.appearances?.append(Appearance(seat: 0, sequence: 1, investigatorID: "batman", createdAt: secondReplaceDate))

        let activeAppearances = game.activeAppearances
        #expect(activeAppearances.count == 3)
        let first = activeAppearances[0]
        #expect(first.investigatorID == "batman")
        #expect(first.seat == 0)
        #expect(first.sequence == 1)
        #expect(first.createdAt == secondReplaceDate)
        let second = activeAppearances[1]
        #expect(second.investigatorID == Investigator.greenHornet().id)
        #expect(second.seat == 1)
        #expect(second.sequence == 0)
        #expect(second.createdAt == now)
        let third = activeAppearances[2]
        #expect(third.investigatorID == Investigator.sherlock().id)
        #expect(third.seat == 2)
        #expect(third.sequence == 0)
        #expect(third.createdAt == now)
    }
}
