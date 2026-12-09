import EldritchData
import SwiftData
import SwiftUI

struct GameListView: View {
    @Query(sort: \Game.startedAt, order: .reverse) private var games: [Game]

    var body: some View {
        if games.isEmpty {
            ContentUnavailableView {
                Label(.noGames, systemImage: "tray")
            } description: {
                Text(.noGamesDescription)
            }
        } else {
            List {
                ForEach(GameListModel.sections(games: games)) { section in
                    Section(section.name) {
                        ForEach(section.games) { game in
                            NavigationLink(value: game.persistentModelID) {
                                Text(game.startedAt, format: .dateTime.month().day().year())
                            }
                        }
                    }
                }
            }
            .navigationTitle(.tabGames)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview("Three Games") {
    NavigationStack {
        GameListView()
    }
    .modelContainer(PreviewData.container())
}

#Preview("No Games") {
    NavigationStack {
        GameListView()
    }
    .modelContainer(PreviewData.container(gameCount: 0))
}
