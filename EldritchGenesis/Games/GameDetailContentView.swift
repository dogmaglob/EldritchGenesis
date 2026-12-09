import EldritchCore
import EldritchData
import SwiftUI

struct GameDetailContentView: View {
    @Bindable var game: Game
    let catalog: Catalog

    var body: some View {
        let model = GameDetailModel(game: game, catalog: catalog)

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
                Picker(.outcome, selection: $game.outcomeRaw) {
                    ForEach(Outcome.allCases, id: \.rawValue) { outcome in
                        Text(outcome.label).tag(outcome.rawValue)
                    }
                }
                if game.outcome == .lost {
                    Picker(.lossReason, selection: $game.lossReasonRaw) {
                        Text(.none).tag(String?.none)
                        ForEach(LossReason.allCases, id: \.rawValue) { reason in
                            Text(reason.label).tag(String?.some(reason.rawValue))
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
        .onChange(of: game.outcomeRaw) { _, newValue in
            if Outcome(rawValue: newValue) != .lost {
                game.lossReasonRaw = nil
            }
        }
    }
}
