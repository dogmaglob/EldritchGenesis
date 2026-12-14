import EldritchCore
import EldritchData
import SwiftUI

struct GameDetailContentView: View {
    @Bindable var game: Game
    let catalog: Catalog

    var body: some View {
        let model = GameDetailModel(game: game, catalog: catalog)
        let outcomeSelection = Binding(
            get: { game.outcomeRaw },
            set: { model.setOutcome($0) }
        )

        List {
            Section(.ancientOne) {
                DisplayNameText(displayName: model.ancientOneName)
            }
            Section(.lineup) {
                ForEach(model.lineup, id: \.seat) { row in
                    DisplayNameText(displayName: row.name)
                }
            }
            Section(.outcome) {
                Picker(.outcome, selection: outcomeSelection) {
                    ForEach(model.outcomeOptions, id: \.raw) { outcome in
                        Text(outcome.label).tag(outcome.raw)
                    }
                }
                if game.outcome == .lost {
                    Picker(.lossReason, selection: $game.lossReasonRaw) {
                        Text(.none).tag(String?.none)
                        ForEach(model.lossReasonOptions, id: \.raw) { reason in
                            Text(reason.label).tag(String?.some(reason.raw))
                        }
                    }
                }
            }
            Section(.notes) {
                TextField(.notes, text: $game.notes, axis: .vertical)
            }
        }
        .navigationTitle(game.startedAt.formatted(date: .abbreviated, time: .omitted))
        .navigationBarTitleDisplayMode(.inline)
    }
}
