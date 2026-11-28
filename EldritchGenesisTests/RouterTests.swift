import EldritchCore
import Testing
@testable import EldritchGenesis

@MainActor
@Suite("Router")
struct RouterTests {

    let setup = Setup(ancientOneID: "cthulhu", investigatorIDs: ["dick-tracy"])

    let router = Router()

    @Test func handOff() {
        router.selectedTab = .settings

        router.handOff(setup: setup)

        #expect(router.pendingSetup == setup)
        #expect(router.selectedTab == .newGame)
    }

    @Test func consumePendingSetup() {
        router.pendingSetup = setup

        #expect(router.consumePendingSetup() == setup)
        #expect(router.pendingSetup == nil)

        #expect(router.consumePendingSetup() == nil)
    }
}
