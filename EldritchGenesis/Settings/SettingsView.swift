import EldritchCore
import SwiftUI

struct SettingsView: View {
    init(catalog: Catalog,
         ownedStore: OwnedExpansionsStore) {
        self.settingsModel = SettingsModel(catalog: catalog,
                                           ownedStore: ownedStore)
    }

    @State private var settingsModel: SettingsModel

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text(.settingsExpansionsSection)) {
                    ForEach(settingsModel.rows) { row in
                        ExpansionRowView(row: row) { owned in
                            settingsModel.set(owned: owned, forExpansionID: row.id)
                        }
                    }
                }
                Section(header: Text(.version(settingsModel.appVersion.version, settingsModel.appVersion.build))) { }
                Section(header: Text(.disclaimer)) { }
            }
            .navigationTitle(.tabSettings)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    let catalog = try! Catalog.bundled()
    SettingsView(catalog: catalog,
                 ownedStore: OwnedExpansionsStore(expansionIDs: Set(catalog.expansions.map(\.id)),
                                                  store: UserDefaults.standard))
}
