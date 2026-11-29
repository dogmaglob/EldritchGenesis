import EldritchCore
import Foundation
import Observation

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

    var investigatorCount: Int = 4

    var setup: Setup?
    var setupError: SetupError?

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
}
