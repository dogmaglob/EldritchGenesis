public struct SeatHistory {
    public let seat: Int
    public let active: Appearance
    public let replaced: [Appearance] // most recent first
}
