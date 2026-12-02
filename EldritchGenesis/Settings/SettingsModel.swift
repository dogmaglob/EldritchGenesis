import EldritchCore
import Observation

@MainActor
@Observable
final class SettingsModel {
    init(catalog: Catalog, ownedStore: OwnedExpansionsStore) {
        self.catalog = catalog
        self.ownedStore = ownedStore
    }

    private let catalog: Catalog
    private let ownedStore: OwnedExpansionsStore

    var rows: [ExpansionRow] {
        catalog.expansions.map { expansion in
            ExpansionRow(id: expansion.id,
                         name: expansion.name,
                         isOwned: ownedStore.isOwned(expansion.id),
                         isLocked: ownedStore.isLocked(expansion.id))
        }
    }

    func set(owned: Bool, forExpansionID expansionID: Expansion.ID) {
        ownedStore.set(owned: owned, forExpansionID: expansionID)
    }

    let appVersion = AppVersion()
}
