import EldritchCore
import SwiftUI

struct SetupRevealView: View {
    let model: NewGameModel

    var body: some View {
        VStack {
            if let ancientOneName = model.ancientOneName {
                HStack {
                    DisplayNameText(displayName: ancientOneName)
                    Button(.reroll, systemImage: "arrow.trianglehead.2.clockwise") {
                        model.rerollAncientOne()
                    }
                    .accessibilityLabel(.rerollWithName(ancientOneName.text))
                    .disabled(!model.canRerollAncientOne)
                }
            }
            ForEach(model.investigatorNames.enumerated(), id: \.offset) { index, name in
                HStack {
                    DisplayNameText(displayName: name)
                    Button(.reroll, systemImage: "arrow.trianglehead.2.clockwise") {
                        model.rerollInvestigator(at: index)
                    }
                    .accessibilityLabel(.rerollWithName(name.text))
                    .disabled(!model.canRerollInvestigators)
                }
            }
        }
    }
}

#Preview {
    let model: NewGameModel = {
        let model = NewGameModel(catalog: try! Catalog.bundled(),
                                 ownedStore: OwnedExpansionsStore(expansionIDs: ["core"],
                                                                  store: UserDefaults.standard),
                                 rng: SystemRandomNumberGenerator())
        model.setup = Setup(ancientOneID: "cthulhu",
                            investigatorIDs: ["shaman", "athlete"])
        return model
    }()
    SetupRevealView(model: model)
}
