import EldritchCore
import EldritchData
import SwiftData
import SwiftUI

struct NewGameView: View {
    init(catalog: Catalog,
         ownedStore: OwnedExpansionsStore) {
        model = NewGameModel(catalog: catalog,
                             ownedStore: ownedStore,
                             rng: SystemRandomNumberGenerator())
    }

    @State private var model: NewGameModel

    @Environment(\.modelContext) private var modelContext

    @Environment(Router.self) var router

    @SceneStorage("newGame.setup") private var storedSetup: String?

    var body: some View {
        NavigationStack {
            if model.setup != nil {
                SetupRevealView(model: model)
                    .toolbar {
                        Button(.newSetup, systemImage: "arrow.uturn.backward", action: model.reset)
                    }
                    .navigationTitle(.tabNewGame)
                    .navigationBarTitleDisplayMode(.inline)
                    .safeAreaInset(edge: .bottom) {
                        Button(.startNewGame) {
                            if let id = model.startGame(context: modelContext) {
                                model.reset()
                                router.open(gameID: id)
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .padding()
                        .font(AppFont.button)
                        .controlSize(.large)
                    }
            } else {
                VStack {
                    if let setupError = model.setupError {
                        ContentUnavailableView {
                            Label(.setupError, systemImage: "exclamationmark.triangle")
                        } description: {
                            Text(setupError.message)
                        }
                    }
                    GenerateControlsView(count: $model.investigatorCount,
                                         range: model.investigatorRange,
                                         generate: model.generate)
                }
            }
        }
        .onChange(of: router.pendingSetup) {
            if let pending = router.consumePendingSetup() { model.adopt(setup: pending) }
        }
        .task {
            model.launch(restoring: storedSetup, pending: router.consumePendingSetup())
        }
        .onChange(of: model.setup) {
            storedSetup = model.encodedSetup
        }
        .onChange(of: model.investigatorRange) {
            model.clampInvestigatorCount()
        }
        .alert(Text(.couldNotStartGame),
               isPresented: $model.showStartError) { }
    }
}

#Preview {
    NewGameView(catalog: try! Catalog.bundled(),
                ownedStore: OwnedExpansionsStore(expansionIDs: ["core"],
                                                 store: UserDefaults.standard))
    .environment(Router())
}
