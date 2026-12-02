import EldritchCore

struct ExpansionRow: Equatable, Identifiable {
    let id: Expansion.ID
    let name: String
    let isOwned: Bool
    let isLocked: Bool
}
