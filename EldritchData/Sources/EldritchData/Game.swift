import EldritchCore
import Foundation
import SwiftData

public typealias Game = EldritchSchemaV1.Game

extension EldritchSchemaV1 {
    @Model
    public final class Game {
        public var startedAt: Date = Date.now
        public var ancientOneID: AncientOne.ID = ""
        public var outcomeRaw: String = Outcome.inProgress.rawValue
        public var lossReasonRaw: String?
        public var notes: String = ""

        @Relationship(deleteRule: .cascade, inverse: \Appearance.game)
        public var appearances: [Appearance]? = []

        public init(setup: Setup, startedAt: Date = .now) {
            self.startedAt = startedAt
            self.ancientOneID = setup.ancientOneID
            self.appearances = setup.investigatorIDs.enumerated().map { seat, id in
                Appearance(seat: seat, investigatorID: id, createdAt: startedAt)
            }
        }

        public var outcome: Outcome? { Outcome(rawValue: outcomeRaw) }

        public var lossReason: LossReason? {
            guard let lossReasonRaw else { return nil }
            return LossReason(rawValue: lossReasonRaw)
        }

        public var lineup: [Appearance] {
            (appearances ?? []).sorted { $0.sortKey < $1.sortKey }
        }

        public var activeAppearances: [Appearance] {
            var latest: [Int: Appearance] = [:]
            for appearance in lineup {
                latest[appearance.seat] = appearance
            }
            return latest.keys.sorted().compactMap { latest[$0] }
        }
    }
}
