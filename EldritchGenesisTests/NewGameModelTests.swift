import EldritchCore
import EldritchCoreTestSupport
import EldritchData
import EldritchDataTestSupport
import SwiftData
import Testing
@testable import EldritchGenesis

@MainActor
@Suite struct NewGameModelTests {

    var catalog: Catalog
    var keyValueStore: FakeKeyValueStore
    var ownedStore: OwnedExpansionsStore
    var rng: RandomNumberGenerator
    var model: NewGameModel

    init() {
        self.catalog = Catalog.test()
        self.keyValueStore = FakeKeyValueStore()
        self.ownedStore = OwnedExpansionsStore(expansionIDs: catalog.owned(), store: keyValueStore)
        self.rng = CounterRNG(seed: 0)
        self.model = NewGameModel(catalog: catalog,
                                  ownedStore: ownedStore,
                                  rng: rng)
    }

    mutating func setupWithFirstExpansionUsed() {
        ownedStore = .test(keyValueStore: keyValueStore)
        model = NewGameModel(catalog: catalog,
                             ownedStore: ownedStore,
                             rng: rng)
    }

    @Test func generate() {
        model.investigatorCount = 2
        model.generate()
        #expect(model.setup?.investigatorIDs.count == 2)
        #expect(model.setup?.investigatorIDs.contains("dick-tracy") == true)
        #expect(model.setup?.investigatorIDs.contains("green-hornet") == true)
        #expect(model.setupError == nil)

        // successful setup clears old error
        model.investigatorCount = 2
        model.generate()
        #expect(model.setupError == nil)
    }

    @Test func generateClampsInvestigatorCount() {
        model.investigatorCount = 9
        model.generate()
        #expect(model.setup?.investigatorIDs.count == 2)
        #expect(model.setupError == nil)
        #expect(model.investigatorCount == 2)

        model.investigatorCount = 0
        model.generate()
        #expect(model.setup?.investigatorIDs.count == 1)
        #expect(model.setupError == nil)
        #expect(model.investigatorCount == 1)
    }

    @Test mutating func generateWithNoAncientOnes() {
        catalog = Catalog.testWithNoAncientOnes()
        ownedStore = OwnedExpansionsStore(expansionIDs: catalog.owned(), store: keyValueStore)
        model = NewGameModel(catalog: catalog,
                             ownedStore: ownedStore,
                             rng: rng)

        model.investigatorCount = 2
        model.generate()
        #expect(model.setup == nil)
        #expect(model.setupError == .noAncientOnes)
    }

    @Test func reset() {
        model.investigatorCount = 2
        model.generate()
        model.reset()
        #expect(model.setup == nil)

        model.setupError = .noAncientOnes
        model.reset()
        #expect(model.setupError == nil)
    }

    @Test mutating func resetClampsInvestigatorCount() {
        setupWithFirstExpansionUsed()

        model.investigatorCount = 3
        model.generate()

        ownedStore.set(owned: false, forExpansionID: "first")
        model.reset()
        #expect(model.investigatorCount == 2)
    }

    @Test mutating func investigatorRange() {
        ownedStore = OwnedExpansionsStore(expansionIDs: ["core", "first"], store: keyValueStore)
        model = NewGameModel(catalog: catalog,
                             ownedStore: ownedStore,
                             rng: rng)
        #expect(model.investigatorRange == (1...2))

        ownedStore.set(owned: true, forExpansionID: "first")
        #expect(model.investigatorRange == (1...3))
    }

    @Test func clampInvestigatorCount() {
        model.investigatorCount = 4
        model.clampInvestigatorCount()
        #expect(model.investigatorCount == 2)
    }

    @Test func rerollAncientOne() {
        model.investigatorCount = 2
        model.generate()
        let firstAncientOne = model.setup?.ancientOneID
        #expect(firstAncientOne != nil)

        model.rerollAncientOne()
        let secondAncientOne = model.setup?.ancientOneID
        #expect(secondAncientOne != nil)
        #expect(firstAncientOne != secondAncientOne)
    }

    @Test mutating func rerollInvestigators() {
        setupWithFirstExpansionUsed()

        model.investigatorCount = 2
        model.generate()
        #expect(model.setup?.investigatorIDs == ["dick-tracy", "green-hornet"])

        model.rerollInvestigator(at: 0)
        #expect(model.setup?.investigatorIDs == ["sherlock", "green-hornet"])
    }

    @Test mutating func canRerollAncientOne() {
        model.investigatorCount = 2
        model.generate()
        #expect(model.canRerollAncientOne)

        catalog = Catalog.testWithOneAncientOne()
        ownedStore = OwnedExpansionsStore(expansionIDs: catalog.owned(), store: keyValueStore)
        model = NewGameModel(catalog: catalog,
                             ownedStore: ownedStore,
                             rng: rng)

        model.generate()
        #expect(!model.canRerollAncientOne)

        model.setup = nil
        #expect(!model.canRerollAncientOne)
    }

    @Test mutating func canRerollInvestigators() {
        ownedStore = .test(firstOwned: false, keyValueStore: keyValueStore) // need the expansion id in the list so we can set it to true later
        model = NewGameModel(catalog: catalog,
                             ownedStore: ownedStore,
                             rng: rng)

        // setup generated and no more investigators in pool
        model.investigatorCount = 2
        model.generate()
        #expect(!model.canRerollInvestigators)

        // this test proves that the model is reading live from the owned store
        ownedStore.set(owned: true, forExpansionID: "first")
        #expect(model.canRerollInvestigators)

        // the case where there is no setup
        model.setup = nil
        #expect(!model.canRerollInvestigators)
    }

    @Test func adopt() {
        let setup = Setup(ancientOneID: "cthulhu", investigatorIDs: ["dick-tracy", "green-hornet"])
        model.setupError = .noAncientOnes // this should be cleared on adopt

        model.adopt(setup: setup)

        #expect(model.setup == setup)
        #expect(model.setupError == nil)
        #expect(model.investigatorCount == 2)
    }

    @Test func displayNames() {
        model.investigatorCount = 2
        model.generate()

        #expect(model.ancientOneName == .name("Cthulhu"))
        #expect(model.investigatorNames == [.name("Dick Tracy"), .name("Green Hornet")])
    }

    @Test func unknownAncientOneName() {
        let setup = Setup(ancientOneID: "bigfoot", investigatorIDs: ["dick-tracy", "green-hornet"])
        model.adopt(setup: setup)

        #expect(model.ancientOneName == .unknown(id: "bigfoot"))
    }

    @Test func unknownInvestigatorName() {
        let setup = Setup(ancientOneID: "cthulhu", investigatorIDs: ["fred", "barney"])
        model.adopt(setup: setup)

        #expect(model.investigatorNames == [.unknown(id: "fred"), .unknown(id: "barney")])
    }

    @Test func encodedSetup() {
        #expect(model.encodedSetup == nil)

        let setup = Setup(ancientOneID: "cthulhu", investigatorIDs: ["dick-tracy", "green-hornet"])
        model.adopt(setup: setup)

        let encodedSetup = model.encodedSetup
        model.setup = nil

        model.restore(from: encodedSetup)
        #expect(model.setup == setup)
    }

    @Test func restoreFailures() {
        model.investigatorCount = 2
        model.generate()
        let setup = model.setup

        model.restore(from: nil)
        #expect(model.setup == setup)

        model.restore(from: "")
        #expect(model.setup == setup)

        model.restore(from: "gobly guk")
        #expect(model.setup == setup)
    }

    @Test func launch() {
        let setup = Setup(ancientOneID: "cthulhu", investigatorIDs: ["dick-tracy", "green-hornet"])
        model.launch(restoring: nil, pending: setup)
        #expect(model.setup == setup)

        let encodedSetup = model.encodedSetup
        model.setup = nil
        model.launch(restoring: encodedSetup, pending: nil)
        #expect(model.setup == setup)

        // if setup exists, then restoring should do nothing
        let newSetup = Setup(ancientOneID: "yig", investigatorIDs: ["sherlock"])
        model.setup = newSetup
        model.launch(restoring: encodedSetup, pending: nil)
        #expect(model.setup == newSetup)

        // who wins?  pending does right now
        model.setup = nil
        model.launch(restoring: encodedSetup, pending: newSetup)
        #expect(model.setup == newSetup)
    }

    @Test func startGamePersistsGame() throws {
        let container = try ModelContainer.test()
        model.investigatorCount = 2
        model.generate()

        let id = try #require(model.startGame(context: container.mainContext))

        let games = try container.fetchGamesFromFreshContext()
        let game = try #require(games.first)
        #expect(games.count == 1)
        #expect(game.persistentModelID == id)
        #expect(game.ancientOneID == model.setup?.ancientOneID)
        #expect(game.lineup.map(\.investigatorID) == model.setup?.investigatorIDs)
        #expect(model.showStartError == false)
    }

    @Test func startGameWithoutSetupReturnsNil() throws {
        let container = try ModelContainer.test()

        #expect(model.startGame(context: container.mainContext) == nil)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<Game>()) == 0)
    }

    @Test func startGameSaveFailureRollsBackAndReturnsNil() throws {
        struct SaveFailure: Error { }

        let container = try ModelContainer.test()
        model.investigatorCount = 2
        model.generate()

        let id = model.startGame(context: container.mainContext) { _ in throw SaveFailure() }

        #expect(id == nil)
        #expect(model.showStartError == true)
        #expect(model.setup != nil)  // the setup is kept for another attempt
        #expect(try container.mainContext.fetchCount(FetchDescriptor<Game>()) == 0)
    }

    // MARK: - Reveal Animation

    @Test func generateStartsWithEverythingHidden() {
        model.investigatorCount = 2
        model.generate()

        #expect(model.revealTotal == 3)
        #expect(model.revealedCount == 0)
        #expect(!model.isAncientOneRevealed)
        #expect(!model.isInvestigatorRevealed(at: 0))
        #expect(!model.isRevealComplete)
    }

    @Test func revealNextShowsAncientOneThenInvestigators() {
        model.investigatorCount = 2
        model.generate()

        model.revealNext()
        #expect(model.isAncientOneRevealed)
        #expect(!model.isInvestigatorRevealed(at: 0))

        model.revealNext()
        #expect(model.isInvestigatorRevealed(at: 0))
        #expect(!model.isInvestigatorRevealed(at: 1))
        #expect(!model.isRevealComplete)

        model.revealNext()
        #expect(model.isInvestigatorRevealed(at: 1))
        #expect(model.isRevealComplete)
    }

    @Test func revealNextStopsAtTotal() {
        model.investigatorCount = 2
        model.generate()

        for _ in 0..<10 {
            model.revealNext()
        }

        #expect(model.revealedCount == model.revealTotal)
    }

    @Test func adoptRevealsEverything() {
        let setup = Setup(ancientOneID: "cthulhu", investigatorIDs: ["dick-tracy", "green-hornet"])
        model.adopt(setup: setup)

        #expect(model.isRevealComplete)
        #expect(model.isAncientOneRevealed)
        #expect(model.isInvestigatorRevealed(at: 1))
    }

    @Test func generateRestartsReveal() {
        model.investigatorCount = 2
        model.generate()
        model.revealAll()
        let previousID = model.revealID

        model.generate()

        #expect(model.revealID != previousID)
        #expect(model.revealedCount == 0)
    }

    @Test func rerollKeepsReveal() {
        model.investigatorCount = 2
        model.generate()
        model.revealAll()
        let previousID = model.revealID

        model.rerollAncientOne()

        #expect(model.revealID == previousID)
        #expect(model.isRevealComplete)
    }
}
