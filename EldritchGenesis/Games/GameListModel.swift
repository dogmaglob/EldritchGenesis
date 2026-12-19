import EldritchCore
import EldritchData
import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class GameListModel {
    var gamePendingDeletion: Game?

    var isConfirmingDelete: Bool {
        get { gamePendingDeletion != nil }
        set { if !newValue { gamePendingDeletion = nil } }
    }

    func requestDelete(game: Game) {
        gamePendingDeletion = game
    }

    func cancelDelete() {
        gamePendingDeletion = nil
    }

    var showDeleteError = false

    func confirmDelete(context: ModelContext,
                       save: (ModelContext) throws -> Void = { try $0.save() }) {
        guard let game = gamePendingDeletion else { return }
        context.delete(game)
        gamePendingDeletion = nil
        do {
            try save(context)
        } catch {
            context.rollback()
            showDeleteError = true
        }
    }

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
