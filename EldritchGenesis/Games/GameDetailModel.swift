import EldritchCore
import EldritchData
import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class GameDetailModel {
    struct LineupRow: Equatable {
        let seat: Int
        let name: DisplayName
        let replaced: [DisplayName]
    }

    init(game: Game,
         catalog: Catalog,
         ownedStore: OwnedExpansionsStore,
         rng: RandomNumberGenerator = SystemRandomNumberGenerator()) {
        self.game = game
        self.catalog = catalog
        self.ownedStore = ownedStore
        self.rng = rng
    }

    let game: Game
    let catalog: Catalog
    let ownedStore: OwnedExpansionsStore
    @ObservationIgnored private var rng: RandomNumberGenerator

    var ancientOneName: DisplayName {
        catalog.displayName(forAncientOne: game.ancientOneID)
    }

    var lineup: [LineupRow] {
        game.seatHistories.map { history in
            LineupRow(seat: history.seat,
                      name: catalog.displayName(forInvestigator: history.active.investigatorID),
                      replaced: history.replaced.map { catalog.displayName(forInvestigator: $0.investigatorID) })
        }
    }

    struct PickerOption: Hashable {
        let raw: String
        let label: String
    }

    var outcomeOptions: [PickerOption] {
        var options = Outcome.allCases.map { PickerOption(raw: $0.rawValue, label: $0.label) }
        if Outcome(rawValue: game.outcomeRaw) == nil {
            options.append(PickerOption(raw: game.outcomeRaw, label: String(localized: .unknown)))
        }
        return options
    }

    var lossReasonOptions: [PickerOption] {
        var options = LossReason.allCases.map { PickerOption(raw: $0.rawValue, label: $0.label) }
        if let lossReasonRaw = game.lossReasonRaw {
            if LossReason(rawValue: lossReasonRaw) == nil {
                options.append(PickerOption(raw: lossReasonRaw, label: String(localized: .unknown)))
            }
        }
        return options
    }

    func setOutcome(_ raw: String) {
        game.outcomeRaw = raw
        if Outcome(rawValue: raw) != .lost {
            game.lossReasonRaw = nil
        }
    }

    var isConfirmingReplacement: Bool {
        get { seatPendingReplacement != nil }
        set { if !newValue { seatPendingReplacement = nil } }
    }

    var seatPendingReplacement: Int?

    func replace(seat: Int) {
        seatPendingReplacement = seat
    }

    func cancelReplacement() {
        seatPendingReplacement = nil
    }

    var showReplaceError = false

    func confirmReplacement(context: ModelContext,
                            save: (ModelContext) throws -> Void = { try $0.save() }) {
        defer { seatPendingReplacement = nil }
        guard let seatPendingReplacement else { return }

        let used = Set(game.lineup.map(\.investigatorID))
        guard let replacement = Randomizer.replacement(excluding: used,
                                                       catalog: catalog,
                                                       owned: ownedStore.ownedIDs,
                                                       using: &rng) else { return }
        guard let appearance = game.activeAppearances.first(where: { $0.seat == seatPendingReplacement }) else { return }
        appearance.eliminated = true
        game.appearances?.append(Appearance(seat: seatPendingReplacement,
                                            sequence: appearance.sequence + 1,
                                            investigatorID: replacement))
        do {
            try save(context)
        } catch {
            context.rollback()
            showReplaceError = true
        }
    }

    var showReplace: Bool {
        game.outcome == .inProgress
    }

    var enableReplace: Bool {
        !Pools.investigators(excluding: Set(game.lineup.map(\.investigatorID)),
                             catalog: catalog,
                             owned: ownedStore.ownedIDs).isEmpty
    }
}
