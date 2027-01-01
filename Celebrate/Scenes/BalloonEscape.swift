/// A balloon that has broken loose. Worked out from the show's seed and time alone, so that
/// replays and videos lose the same balloons at the same moments.
struct BalloonEscape: Equatable, Sendable {
    /// Seconds after which the runaway is far out of sight.
    static let flightTime: Float = 25

    var balloon: Int
    /// Show time at which it broke loose.
    var start: Float

    /// The most recent escape at `time`, if there has been one.
    static func latest(
        seed: UInt64, time: Float, balloonCount: Int, timing: EventTiming = .normal
    ) -> BalloonEscape? {
        guard balloonCount > 0 else { return nil }
        var random = SeededGenerator(seed: seed ^ 0xBA11_0075)
        var result: BalloonEscape?
        var next = timing.since + random.float(timing.balloonInterval)
        while next <= time {
            result = BalloonEscape(
                balloon: Int.random(in: 0..<balloonCount, using: &random), start: next
            )
            next += random.float(timing.balloonInterval)
        }
        return result
    }
}
