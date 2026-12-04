import EldritchCore
import Foundation

struct AppearanceKey: Comparable {
    let seat: Int
    let sequence: Int
    let createdAt: Date
    let investigatorID: Investigator.ID

    static func < (lhs: Self, rhs: Self) -> Bool {
        (lhs.seat, lhs.sequence, lhs.createdAt, lhs.investigatorID) < (rhs.seat, rhs.sequence, rhs.createdAt, rhs.investigatorID)
    }
}
