import EldritchCore
import EldritchCoreTestSupport
import Foundation
import SwiftData
import Testing
@testable import EldritchData

@MainActor
@Suite struct MigrationFixtureTests {
    @Test(.disabled("Used to generate the V1 fixture"))
    func generateV1Fixture() throws {
        let dir = URL.temporaryDirectory.appending(path: "fixture-gen", directoryHint: .isDirectory)
        try? FileManager.default.removeItem(at: dir)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let url = dir.appending(path: "V1.store")

        let container = try EldritchDataStore.makeContainer(url: url)
        let setup = Setup(ancientOneID: AncientOne.cthulhu().id,
                          investigatorIDs: [
                            Investigator.dickTracy().id,
                            Investigator.greenHornet().id,
                            Investigator.sherlock().id
                          ])
        let game = Game(setup: setup,
                        startedAt: Date(timeIntervalSince1970: 4_200_000_000))
        game.notes = "fixture"
        container.mainContext.insert(game)
        try container.mainContext.save()
        print("fixture at: ", dir.path())
    }

    @Test func opensV1Store() throws {
        let fixture = try #require(Bundle.module.url(forResource: "V1",
                                                     withExtension: "store",
                                                     subdirectory: "Fixtures"))

        // copy first, dont want to modify the bundle resource
        let dir = URL.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let copy = dir.appending(path: "V1.store")
        try FileManager.default.copyItem(at: fixture, to: copy)

        let container = try EldritchDataStore.makeContainer(url: copy)
        let games = try container.mainContext.fetch(FetchDescriptor<Game>())
        let game = try #require(games.first)

        #expect(games.count == 1)
        #expect(game.ancientOneID == AncientOne.cthulhu().id)
        #expect(game.startedAt == Date(timeIntervalSince1970: 4_200_000_000))
        #expect(game.notes == "fixture")
        #expect(game.lineup.map(\.investigatorID) == [
            Investigator.dickTracy().id,
            Investigator.greenHornet().id,
            Investigator.sherlock().id
        ])
        #expect(game.lineup.allSatisfy { $0.game?.persistentModelID == game.persistentModelID })
    }
}
