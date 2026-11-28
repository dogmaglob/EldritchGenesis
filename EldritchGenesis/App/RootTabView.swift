import EldritchCore
import SwiftUI

struct RootTabView: View {
    let catalog: Catalog

    @Environment(Router.self) var router

    var body: some View {
        @Bindable var router = router
        TabView(selection: $router.selectedTab) {
            Tab(.tabNewGame, systemImage: "plus.app", value: .newGame) {
                NewGameView()
            }
            Tab(.tabGames, systemImage: "dice", value: .games) {
                Text(.tabGames)
            }
            Tab(.tabSettings, systemImage: "gear", value: .settings) {
                Text(.tabSettings)
            }
        }
    }
}
