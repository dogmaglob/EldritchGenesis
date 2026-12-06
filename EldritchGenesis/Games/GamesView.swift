import SwiftData
import SwiftUI

struct GamesView: View {
    @Environment(Router.self) private var router

    var body: some View {
        @Bindable var router = router
        NavigationStack(path: $router.gamesPath) {
            GamesListView()
                .navigationDestination(for: PersistentIdentifier.self) { id in
                    Text(String(describing: id))
                }
        }
    }
}

#Preview {
    GamesView()
        .environment(Router())
        .modelContainer(PreviewData.container())
}
