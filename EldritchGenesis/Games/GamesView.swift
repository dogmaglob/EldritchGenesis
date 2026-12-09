import EldritchCore
import SwiftData
import SwiftUI

struct GamesView: View {
    @Environment(Router.self) private var router

    let catalog: Catalog

    var body: some View {
        @Bindable var router = router
        NavigationStack(path: $router.gamesPath) {
            GameListView()
                .navigationDestination(for: PersistentIdentifier.self) { id in
                    GameDetailView(gameID: id, catalog: catalog)
                }
        }
    }
}

#Preview("Three Games") {
    GamesView(catalog: try! Catalog.bundled())
        .environment(Router())
        .modelContainer(PreviewData.container())
}

#Preview("No Games") {
    GamesView(catalog: try! Catalog.bundled())
        .environment(Router())
        .modelContainer(PreviewData.container(gameCount: 0))
}
