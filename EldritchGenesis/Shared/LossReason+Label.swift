import EldritchCore
import Foundation

extension LossReason {
    var label: String {
        switch self {
        case .allInvestigatorsEliminated: String(localized: .allInvestigatorsEliminated)
        case .emptyMythosDeck: String(localized: .emptyMythosDeck)
        case .effectTriggered: String(localized: .effectTriggered)
        case .awakenedAncientOne: String(localized: .awakenedAncientOne)
        }
    }
}
