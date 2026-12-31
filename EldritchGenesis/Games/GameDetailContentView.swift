import EldritchCore
import EldritchData
import SwiftData
import SwiftUI

struct GameDetailContentView: View {
    @Bindable var game: Game

    @State private var model: GameDetailModel

    @Environment(\.modelContext) private var modelContext

    init(game: Game, catalog: Catalog, ownedStore: OwnedExpansionsStore) {
        self.game = game
        _model = State(initialValue:GameDetailModel(game: game,
                                                    catalog: catalog,
                                                    ownedStore: ownedStore))
    }

    var body: some View {
        @Bindable var model = model

        let outcomeSelection = Binding(
            get: { game.outcomeRaw },
            set: { model.setOutcome($0) }
        )

        List {
            Section {
                DisplayNameText(displayName: model.ancientOneName)
                    .font(AppFont.ancientOneDetail)
            } header: {
                Text(.ancientOne)
                    .font(AppFont.listHeader)
            }
            Section {
                ForEach(model.lineup, id: \.seat) { row in
                    VStack(alignment: .leading) {
                        HStack {
                            DisplayNameText(displayName: row.name)
                                .font(AppFont.investigatorDetail)
                            if model.showReplace {
                                Spacer()
                                Button(.replace) {
                                    model.replace(seat: row.seat)
                                }
                                .disabled(!model.enableReplace)
                            }
                        }
                        if !row.replaced.isEmpty {
                            Text(.replaced(row.replaced.map(\.text).formatted(.list(type: .and))))
                                .font(AppFont.replacedDetail)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            } header: {
                Text(.lineup)
                    .font(AppFont.listHeader)
            } footer: {
                if !model.enableReplace {
                    Text(.replaceDisabled)
                }
            }
            Section {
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
            } header: {
                Text(.outcome)
                    .font(AppFont.listHeader)
            }
            Section {
                TextField(.notes, text: $game.notes, axis: .vertical)
                    .font(AppFont.listRow)
            } header: {
                Text(.notes)
                    .font(AppFont.listHeader)
            }
        }
        .navigationTitle(game.startedAt.formatted(date: .abbreviated, time: .omitted))
        .navigationBarTitleDisplayMode(.inline)
        .alert(.confirmReplacement,
               isPresented: $model.isConfirmingReplacement
        ) {
            Button(.replace, role: .destructive) {
                model.confirmReplacement(context: modelContext)
            }
            Button(.cancel, role: .cancel) {
                model.cancelReplacement()
            }
        } message: {
            Text(.destructiveWarning)
        }
        .alert(Text(.couldNotReplaceInvestigator),
               isPresented: $model.showReplaceError) { }
    }
}

#if DEBUG
#Preview {
    let container = PreviewData.container()
    let games = (try? container.mainContext.fetch(FetchDescriptor<Game>())) ?? []
    let catalog = try! Catalog.bundled()

    GameDetailContentView(game: games.first!,
                          catalog: catalog,
                          ownedStore: OwnedExpansionsStore(expansionIDs: Set(catalog.expansions.map(\.id)),
                                                           store: UserDefaults.standard))
    .modelContainer(container)
}
#endif
