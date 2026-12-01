import EldritchCore
import Foundation

extension DisplayName {
    var text: String {
        switch self {
        case .name(let name): name
        case .unknown(let id): String(localized: .unknownName(id))
        }
    }
}
