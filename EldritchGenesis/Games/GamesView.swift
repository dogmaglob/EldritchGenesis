import EldritchCore
import SwiftData
import SwiftUI

struct GamesView: View {
    @Environment(Router.self) private var router

    let catalog: Catalog
    let ownedStore: OwnedExpansionsStore

    var body: some View {
        @Bindable var router = router
        NavigationStack(path: $router.gamesPath) {
            GameListView()
                .navigationDestination(for: PersistentIdentifier.self) { id in
                    GameDetailView(gameID: id, catalog: catalog, ownedStore: ownedStore)
                }
        }
    }
}

#if DEBUG
#Preview("Three Games") {
    let catalog = try! Catalog.bundled()
    GamesView(catalog: catalog,
              ownedStore: OwnedExpansionsStore(expansionIDs: Set(catalog.expansions.map(\.id)),
                                               store: UserDefaults.standard))
        .environment(Router())
        .modelContainer(PreviewData.container())
}

#Preview("No Games") {
    let catalog = try! Catalog.bundled()
    GamesView(catalog: catalog,
              ownedStore: OwnedExpansionsStore(expansionIDs: Set(catalog.expansions.map(\.id)),
                                               store: UserDefaults.standard))
        .environment(Router())
        .modelContainer(PreviewData.container(gameCount: 0))
}
#endif
