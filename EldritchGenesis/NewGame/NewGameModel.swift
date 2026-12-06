import EldritchCore
import EldritchData
import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class NewGameModel {
    init(catalog: Catalog,
         ownedStore: OwnedExpansionsStore,
         rng: RandomNumberGenerator) {
        self.catalog = catalog
        self.ownedStore = ownedStore
        self.rng = rng
    }

    private let catalog: Catalog
    private let ownedStore: OwnedExpansionsStore
    @ObservationIgnored private var rng: RandomNumberGenerator

    var investigatorRange: ClosedRange<Int> {
        let available = Pools.investigators(excluding: [], catalog: catalog, owned: ownedStore.ownedIDs).count
        let upper = min(Randomizer.investigatorRange.upperBound, available)
        return Randomizer.investigatorRange.lowerBound...max(upper, Randomizer.investigatorRange.lowerBound)
    }

    var investigatorCount: Int = 4

    var setup: Setup?
    var setupError: SetupError?

    var showStartError = false

    var ancientOneName: DisplayName? {
        guard let setup else { return nil }
        return catalog.displayName(forAncientOne: setup.ancientOneID)
    }

    var investigatorNames: [DisplayName] {
        setup?.investigatorIDs.map { catalog.displayName(forInvestigator: $0) } ?? []
    }

    var canRerollAncientOne: Bool {
        guard let setup else { return false }
        return !Pools.ancientOnes(excluding: setup.ancientOneID, catalog: catalog, owned: ownedStore.ownedIDs).isEmpty
    }

    var canRerollInvestigators: Bool {
        guard let setup else { return false }
        return !Pools.investigators(excluding: Set(setup.investigatorIDs), catalog: catalog, owned: ownedStore.ownedIDs).isEmpty
    }

    var encodedSetup: String? {
        guard let setup,
              let data = try? JSONEncoder().encode(setup) else { return nil }
        return String(decoding: data, as: UTF8.self)
    }

    func restore(from encoded: String?) {
        guard let encoded,
              let setup = try? JSONDecoder().decode(Setup.self, from: Data(encoded.utf8)) else { return }
        adopt(setup: setup)
    }

    func launch(restoring: String?, pending: Setup?) {
        if setup == nil { restore(from: restoring) }
        if let pending { adopt(setup: pending) }
    }

    func adopt(setup: Setup) {
        self.setup = setup
        setupError = nil
        investigatorCount = setup.investigatorIDs.count
    }

    func generate() {
        clampInvestigatorCount() // safety net - stale count never reaches randomizer
        do throws(SetupError) {
            setup = try Randomizer.generate(investigatorCount: investigatorCount,
                                            catalog: catalog,
                                            owned: ownedStore.ownedIDs,
                                            using: &rng)
            setupError = nil
        } catch {
            setup = nil
            setupError = error
        }
    }

    func reset() {
        setup = nil
        setupError = nil
        clampInvestigatorCount() // expansions owned could have changed
    }

    func clampInvestigatorCount() {
        let range = investigatorRange
        investigatorCount = min(max(investigatorCount, range.lowerBound), range.upperBound)
    }

    func rerollAncientOne() {
        guard let currentSetup = setup else { return }
        do throws(SetupError) {
            setup = try Randomizer.rerollAncientOne(in: currentSetup,
                                                    catalog: catalog,
                                                    owned: ownedStore.ownedIDs,
                                                    using: &rng)
        } catch {
            assertionFailure("\(error)")
        }
    }

    func rerollInvestigator(at index: Int) {
        guard let currentSetup = setup else { return }
        do throws(SetupError) {
            setup = try Randomizer.rerollInvestigator(at: index,
                                                      in: currentSetup,
                                                      catalog: catalog,
                                                      owned: ownedStore.ownedIDs,
                                                      using: &rng)
        } catch {
            assertionFailure("\(error)")
        }
    }

    func startGame(context: ModelContext,
                   save: (ModelContext) throws -> Void = { try $0.save() }) -> PersistentIdentifier? {
        guard let setup else { return nil }
        let game = Game(setup: setup)
        context.insert(game)
        do {
            try save(context)
            return game.persistentModelID
        } catch {
            context.rollback()
            showStartError = true
            return nil
        }
    }
}
