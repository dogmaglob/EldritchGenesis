import EldritchCore
import SwiftUI

struct RootTabView: View {
    let catalog: Catalog

    @State private var ownedStore: OwnedExpansionsStore

    @Environment(Router.self) private var router

    init(catalog: Catalog) {
        self.catalog = catalog
        self.ownedStore = OwnedExpansionsStore(expansionIDs: Set(catalog.expansions.map { $0.id }),
                                               store: UserDefaults.standard)
    }

    var body: some View {
        @Bindable var router = router
        TabView(selection: $router.selectedTab) {
            Tab(.tabNewGame, systemImage: "plus.app", value: .newGame) {
                NewGameView(catalog: catalog, ownedStore: ownedStore)
            }
            Tab(.tabGames, systemImage: "dice", value: .games) {
                GamesView(catalog: catalog, ownedStore: ownedStore)
            }
            Tab(.tabSettings, systemImage: "gear", value: .settings) {
                SettingsView(catalog: catalog, ownedStore: ownedStore)
            }
        }
    }
}
