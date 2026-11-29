public struct FixedSequenceRNG: RandomNumberGenerator {
    private let sequence: [UInt64]
    private var index: Int

    public init(sequence: [UInt64], index: Int) {
        self.sequence = sequence
        self.index = index
    }

    public mutating func next() -> UInt64 {
        let value = sequence[index]
        index += 1
        return value
    }
}
