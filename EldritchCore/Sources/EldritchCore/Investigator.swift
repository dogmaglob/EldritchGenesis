public struct Investigator: Codable, Hashable, Identifiable, Sendable {
    public let name: String
    public let expansion: Expansion.ID
    public let id: String

    public init(name: String,
                expansion: Expansion.ID,
                id: String) {
        self.name = name
        self.expansion = expansion
        self.id = id
    }
}
