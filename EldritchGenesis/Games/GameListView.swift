import EldritchData
import SwiftData
import SwiftUI

struct GameListView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Game.startedAt, order: .reverse) private var games: [Game]

    @State private var model = GameListModel()

    var body: some View {
        @Bindable var model = model

        if games.isEmpty {
            ContentUnavailableView {
                Label(.noGames, systemImage: "tray")
            } description: {
                Text(.noGamesDescription)
            }
        } else {
            List {
                ForEach(GameListModel.sections(games: games)) { section in
                    Section {
                        ForEach(section.games) { game in
                            NavigationLink(value: game.persistentModelID) {
                                Text(game.startedAt, format: .dateTime.month().day().year())
                                    .font(AppFont.listRow)
                            }
                            .swipeActions(allowsFullSwipe: false) {
                                Button(.delete) {
                                    model.requestDelete(game: game)
                                }
                                .tint(.red)
                            }
                        }
                    } header: {
                        Text(section.name)
                            .font(AppFont.listHeader)
                    }
                }
            }
            .navigationTitle(.tabGames)
            .navigationBarTitleDisplayMode(.inline)
            .alert(.confirmDelete,
                   isPresented: $model.isConfirmingDelete,
            ) {
                Button(.delete, role: .destructive) {
                    model.confirmDelete(context: modelContext)
                }
                Button(.cancel, role: .cancel) {
                    model.cancelDelete()
                }
            } message: {
                Text(.destructiveWarning)
            }
            .alert(Text(.couldNotDeleteGame),
                   isPresented: $model.showDeleteError) { }
        }
    }
}

#if DEBUG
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
#endif
