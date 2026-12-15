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
            seatHistories.map(\.active)
        }

        public var seatHistories: [SeatHistory] {
            let lineupBySeat = Dictionary(grouping: lineup, by: \.seat).sorted { $0.key < $1.key }
            return lineupBySeat.compactMap { seat, appearances in
                guard let active = appearances.last else { return nil }
                return SeatHistory(seat: seat,
                                   active: active,
                                   replaced: appearances.dropLast().reversed())
            }
        }
    }
}
