import EldritchData
import SwiftData
import SwiftUI

struct GamesListView: View {
    @Query(sort: \Game.startedAt, order: .reverse) private var games: [Game]

    var body: some View {
        List(games) { game in
            NavigationLink(value: game.persistentModelID) {
                Text(game.startedAt, format: .dateTime.month().day().year())
            }
        }
        .navigationTitle(.tabGames)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        GamesListView()
    }
    .modelContainer(PreviewData.container())
}
