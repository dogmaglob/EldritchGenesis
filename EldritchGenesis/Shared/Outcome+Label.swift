import EldritchCore
import Foundation

extension Outcome {
    var label: String {
        switch self {
        case .inProgress: String(localized: .inProgress)
        case .won: String(localized: .won)
        case .lost: String(localized: .lost)
        case .abandoned: String(localized: .abandoned)
        }
    }
}
