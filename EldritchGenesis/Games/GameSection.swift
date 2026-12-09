import EldritchData

struct GameSection: Equatable, Identifiable {
    let name: String
    let games: [Game]
    let id: GameListSectionID
}
