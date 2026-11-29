import EldritchCore
import SwiftUI

struct NewGameView: View {
    init(catalog: Catalog,
         ownedStore: OwnedExpansionsStore) {
        model = NewGameModel(catalog: catalog,
                             ownedStore: ownedStore,
                             rng: SystemRandomNumberGenerator())
    }

    @State private var model: NewGameModel

    @Environment(Router.self) var router

    @SceneStorage("newGame.setup") private var storedSetup: String?

    var body: some View {
        Text(.tabNewGame)
            .onChange(of: router.pendingSetup) {
                if let pending = router.consumePendingSetup() { model.adopt(setup: pending) }
            }
            .task {
                model.launch(restoring: storedSetup, pending: router.consumePendingSetup())
            }
            .onChange(of: model.setup) {
                storedSetup = model.encodedSetup
            }

    }
}

