import EldritchCore
import EldritchData
import SwiftData
import SwiftUI

@main struct EldritchGenesisApp: App {
    private let catalog: Result<Catalog, CatalogError>

    private let container: Result<ModelContainer, any Error>

    @State private var router = Router()

    init() {
        do throws(CatalogError) {
            catalog = .success(try Catalog.bundled())
        } catch {
            catalog = .failure(error)
        }
        container = Result { try EldritchDataStore.makeContainer() }
    }

    var body: some Scene {
        WindowGroup {
            switch catalog {
            case .success(let catalog):
                switch container {
                case .success(let container):
                    RootTabView(catalog: catalog)
                        .environment(router)
                        .modelContainer(container)
                case .failure(let error):
                    ContainerUnavailableView(error: error)
                }
            case .failure(let error):
                CatalogUnavailableView(error: error)
            }
        }
    }
}
