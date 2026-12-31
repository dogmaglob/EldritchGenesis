import EldritchCore
import EldritchData
import SwiftData
import SwiftUI

struct GameDetailView: View {

    private let catalog: Catalog
    private let ownedStore: OwnedExpansionsStore

    @Query private var matches: [Game]

    init(gameID: PersistentIdentifier,
         catalog: Catalog,
         ownedStore: OwnedExpansionsStore) {
        self.catalog = catalog
        self.ownedStore = ownedStore

        let id = gameID
        _matches = Query(filter: #Predicate<Game> { $0.persistentModelID == id })
    }

    var body: some View {
        if let game = matches.first {
            GameDetailContentView(game: game,
                                  catalog: catalog,
                                  ownedStore: ownedStore)
        } else {
            ContentUnavailableView(.gameNotFound, systemImage: "questionmark.folder")
        }
    }
}

#if DEBUG
#Preview {
    let container = PreviewData.container()
    let games = (try? container.mainContext.fetch(FetchDescriptor<Game>())) ?? []

    NavigationStack {
        let catalog = try! Catalog.bundled()
        GameDetailView(gameID: games.first!.persistentModelID,
                       catalog: catalog,
                       ownedStore: OwnedExpansionsStore(expansionIDs: Set(catalog.expansions.map(\.id)),
                                                        store: UserDefaults.standard))
        .modelContainer(container)
    }
}
#endif
