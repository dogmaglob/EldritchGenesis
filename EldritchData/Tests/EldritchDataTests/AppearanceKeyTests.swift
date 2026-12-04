import Foundation
import Testing
@testable import EldritchData

@Suite struct AppearanceKeyTests {
    @Test func ordersBySeat() {
        let seat1 = Appearance(seat: 1, investigatorID: "batman")
        let seat2 = Appearance(seat: 2, investigatorID: "robin")
        #expect(seat1.sortKey < seat2.sortKey)
    }

    @Test func thenBySequence() {
        let seq0 = Appearance(seat: 1, sequence: 0, investigatorID: "batman")
        let seq1 = Appearance(seat: 1, sequence: 1, investigatorID: "batman")
        #expect(seq0.sortKey < seq1.sortKey)
    }

    @Test func thenByCreatedAt() {
        let createdFirst = Appearance(seat: 1, investigatorID: "batman", createdAt: .distantPast)
        let createdSecond = Appearance(seat: 1, investigatorID: "dark-knight", createdAt: .distantFuture)
        #expect(createdFirst.sortKey < createdSecond.sortKey)
    }

    @Test func thenByInvestigatorID() {
        let now = Date.now
        let batman = Appearance(seat: 1, investigatorID: "batman", createdAt: now)
        let yogi = Appearance(seat: 1, investigatorID: "yogi", createdAt: now)
        #expect(batman.sortKey < yogi.sortKey)
    }

    @Test func equal() {
        let now = Date.now
        let batman1 = Appearance(seat: 1, investigatorID: "batman", createdAt: now)
        let batman2 = Appearance(seat: 1, investigatorID: "batman", createdAt: now)
        #expect(batman1.sortKey == batman2.sortKey)
    }
}
