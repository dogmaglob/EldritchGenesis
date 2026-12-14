import EldritchCore
import EldritchData
import Foundation
import Observation

@MainActor
@Observable
final class GameDetailModel {
    struct LineupRow {
        let seat: Int
        let name: DisplayName
    }

    init(game: Game,
         catalog: Catalog) {
        self.game = game
        self.catalog = catalog
    }

    let game: Game
    let catalog: Catalog

    var ancientOneName: DisplayName {
        catalog.displayName(forAncientOne: game.ancientOneID)
    }

    var lineup: [LineupRow] {
        game.activeAppearances.map { appearance in
            LineupRow(seat: appearance.seat,
                      name: catalog.displayName(forInvestigator: appearance.investigatorID))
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
}
