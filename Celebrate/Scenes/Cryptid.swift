import simd

/// A shy giant that strolls across behind the trees about once a minute.
struct Cryptid: Sendable {
    enum Species: Sendable {
        case yeti, bigfoot
    }

    /// Seconds to cross from one side to the other.
    static let crossing: Float = 18

    var species: Species
    /// How far back its path lies.
    var depth: Float

    /// Where it is, which way it faces, and its stride, if it is out walking.
    func walk(seed: UInt64, time: Float, timing: EventTiming) -> SaucerVisit.Cow? {
        guard var visit = Occurrence.latest(
            seed: seed, salt: 0x0B16_0004, interval: timing.cryptidInterval,
            time: time, since: timing.since
        ) else { return nil }
        let since = time - visit.start
        guard since < Self.crossing else { return nil }
        let direction: Float = visit.random.next().isMultiple(of: 2) ? 1 : -1
        let x = direction * (-48 + 96 * since / Self.crossing)
        var walk = SaucerVisit.Cow(position: [x, 0, depth], turn: direction > 0 ? 0 : .pi)
        walk.stride = sin(since * 4.2)
        walk.position.y = abs(cos(since * 4.2)) * 0.35
        return walk
    }
}
