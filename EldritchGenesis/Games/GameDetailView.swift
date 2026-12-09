import EldritchCore
import EldritchData
import SwiftData
import SwiftUI

struct GameDetailView: View {

    private let catalog: Catalog

    @Query private var matches: [Game]

    init(gameID: PersistentIdentifier,
         catalog: Catalog) {
        self.catalog = catalog

        let id = gameID
        _matches = Query(filter: #Predicate<Game> { $0.persistentModelID == id })
    }

    var body: some View {
        if let game = matches.first {
            GameDetailContentView(game: game, catalog: catalog)
        } else {
            ContentUnavailableView(.gameNotFound, systemImage: "questionmark.folder")
        }
    }
}

#Preview {
    let container = PreviewData.container()
    let games = (try? container.mainContext.fetch(FetchDescriptor<Game>())) ?? []

    NavigationStack {
        GameDetailView(gameID: games.first!.persistentModelID,
                       catalog: try! Catalog.bundled())
        .modelContainer(container)
    }
}
