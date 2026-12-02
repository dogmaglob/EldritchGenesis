import EldritchCore
import Testing
@testable import EldritchGenesis

@MainActor
@Suite struct DisplayNameTextTests {
    @Test func text() {
        #expect(DisplayName.name("Cthulhu").text == "Cthulhu")
        #expect(DisplayName.unknown(id: "bigfoot").text == "Unknown (bigfoot)")
    }
}
