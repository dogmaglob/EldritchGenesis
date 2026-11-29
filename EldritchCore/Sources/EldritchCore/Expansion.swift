public struct Expansion: Codable, Hashable, Identifiable, Sendable {
    public let name: String
    public let id: String

    public init(name: String,
                id: String) {
        self.name = name
        self.id = id
    }
}
