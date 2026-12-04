import EldritchCore
import Foundation
import SwiftData

public typealias Appearance = EldritchSchemaV1.Appearance

extension EldritchSchemaV1 {
    @Model
    public final class Appearance {
        public var seat: Int = 0 // investigator's position at the table
        public var sequence: Int = 0 // 0 = starting investigator, 1+ = replacement at this seat
        public var createdAt: Date = Date.now
        public var investigatorID: Investigator.ID = ""
        public var eliminated: Bool = false
        public var game: Game?

        public init(seat: Int, sequence: Int = 0, investigatorID: String, createdAt: Date = .now) {
            self.seat = seat
            self.sequence = sequence
            self.investigatorID = investigatorID
            self.createdAt = createdAt
        }

        var sortKey: AppearanceKey {
            AppearanceKey(seat: seat, sequence: sequence, createdAt: createdAt, investigatorID: investigatorID)
        }
    }
}
