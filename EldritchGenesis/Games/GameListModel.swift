import EldritchCore
import EldritchData
import Foundation

enum GameListModel {
    // keeps the order, just groups by inProgress vs everything else
    static func sections(games: [Game]) -> [GameSection] {
        var inProgress: [Game] = []
        var finished: [Game] = []

        for game in games {
            if game.outcome == .inProgress {
                inProgress.append(game)
            } else {
                finished.append(game)
            }
        }

        var sections: [GameSection] = []
        if !inProgress.isEmpty {
            sections.append(GameSection(name: String(localized: .inProgressSection), games: inProgress, id: .inProgress))
        }
        if !finished.isEmpty {
            sections.append(GameSection(name: String(localized: .finishedSection), games: finished, id: .finished))
        }
        return sections
    }
}
