import SwiftUI

struct NewGameView: View {
    @Environment(Router.self) var router

    @State private var model = NewGameModel()

    var body: some View {
        Text(.tabNewGame)
            .onChange(of: router.pendingSetup, initial: true) {
                if let setup = router.consumePendingSetup() {
                    model.setup = setup
                }
            }
    }
}

