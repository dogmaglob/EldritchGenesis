import EldritchCore
import EldritchData

struct GameDetailModel {
    struct LineupRow {
        let seat: Int
        let name: DisplayName
    }

    init(game: Game,
         catalog: Catalog) {
        self.game = game
        self.catalog = catalog
    }

    let game: Game
    let catalog: Catalog

    var ancientOneName: DisplayName {
        catalog.displayName(forAncientOne: game.ancientOneID)
    }

    var lineup: [LineupRow] {
        game.activeAppearances.map { appearance in
            LineupRow(seat: appearance.seat,
                      name: catalog.displayName(forInvestigator: appearance.investigatorID))
        }
    }
}
