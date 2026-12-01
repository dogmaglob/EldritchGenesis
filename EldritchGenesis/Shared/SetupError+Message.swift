import EldritchCore
import Foundation

extension SetupError {
    var message: LocalizedStringResource {
        switch self {
        case .notEnoughInvestigators(let requested, let available): .errorNotEnoughInvestigators(requested, available)
        case .noAncientOnes: .errorNoAncientOnes
        case .invalidInvestigatorCount, .invalidIndex, .noAlternativeAncientOne, .noAlternativeInvestigator: .errorSetupGeneric
        }
    }
}
