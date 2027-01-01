/// Something that happens every so often, at random intervals. Worked out from the show's
/// seed and time alone, so that replays and videos see it at the same moments.
struct Occurrence: Sendable {
    /// Show time at which it began.
    var start: Float
    /// For the choices that belong to this one occurrence.
    var random: SeededGenerator

    /// The most recent occurrence at `time`, if there has been one.
    static func latest(
        seed: UInt64, salt: UInt64, interval: ClosedRange<Float>, time: Float, since: Float = 0
    ) -> Occurrence? {
        var random = SeededGenerator(seed: seed ^ salt)
        var result: Occurrence?
        var next = since + random.float(interval)
        while next <= time {
            result = Occurrence(start: next, random: SeededGenerator(seed: random.next()))
            next += random.float(interval)
        }
        return result
    }
}
