import EldritchCore
import EldritchData
import Foundation
import SwiftData

#if DEBUG
enum PreviewData {
    @MainActor
    static func container(gameCount: Int = 3) -> ModelContainer {
        guard let container = try? EldritchDataStore.makeContainer(inMemory: true) else {
            fatalError("preview container failed")
        }
        let day: TimeInterval = 86_400
        for offset in 0..<gameCount {
            let setup = Setup(ancientOneID: "cthulhu",
                              investigatorIDs: ["dick-tracy", "green-hornet"])
            container.mainContext.insert(
                Game(setup: setup, startedAt: .now.addingTimeInterval(-day * Double(offset)))
            )
        }
        do {
            try container.mainContext.save()
        } catch {
            fatalError("save failed - \(error)")
        }
        return container
    }
}
#endif
