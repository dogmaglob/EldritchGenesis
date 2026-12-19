import EldritchCoreTestSupport
@testable import EldritchGenesis

extension OwnedExpansionsStore {
    // always owns "core", and owns "first" only when `firstOwned`
    static func test(firstOwned: Bool = true,
                     keyValueStore: FakeKeyValueStore = FakeKeyValueStore()) -> OwnedExpansionsStore {
        let store = OwnedExpansionsStore(expansionIDs: ["core", "first"], store: keyValueStore)
        store.set(owned: firstOwned, forExpansionID: "first")
        return store
    }
}
