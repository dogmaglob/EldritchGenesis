import EldritchCore
import EldritchCoreTestSupport
import Testing
@testable import EldritchGenesis

@MainActor
@Suite struct SettingsModelTests {

    @Test func rows() {
        let catalog = Catalog.test()
        let keyValueStore = FakeKeyValueStore()
        let store = OwnedExpansionsStore(expansionIDs: ["core", "first"], store: keyValueStore)
        let model = SettingsModel(catalog: catalog,
                                  ownedStore: store)
        #expect(model.rows == [
            ExpansionRow(id: "core", name: "core", isOwned: true, isLocked: true),
            ExpansionRow(id: "first", name: "first", isOwned: false, isLocked: false)
        ])

        model.set(owned: true, forExpansionID: "first")
        #expect(model.rows == [
            ExpansionRow(id: "core", name: "core", isOwned: true, isLocked: true),
            ExpansionRow(id: "first", name: "first", isOwned: true, isLocked: false)
        ])

        model.set(owned: false, forExpansionID: "core")
        #expect(model.rows == [
            ExpansionRow(id: "core", name: "core", isOwned: true, isLocked: true),
            ExpansionRow(id: "first", name: "first", isOwned: true, isLocked: false)
        ])

        let secondStore = OwnedExpansionsStore(expansionIDs: ["core", "first"], store: keyValueStore)
        let secondModel = SettingsModel(catalog: catalog,
                                        ownedStore: secondStore)
        #expect(secondModel.rows == [
            ExpansionRow(id: "core", name: "core", isOwned: true, isLocked: true),
            ExpansionRow(id: "first", name: "first", isOwned: true, isLocked: false)
        ])
    }
}
