/// Whoever tends the lighthouse, out now and then to wave a sparkler from the rocks.
struct LighthouseKeeper: Equatable, Sendable {
    /// Seconds to walk out from the door, and to walk back.
    static let walk: Float = 2
    /// Seconds into a show before the first appearance.
    static let first: Float = 15

    /// How far they have come from the door (0) to their spot on the rocks (1).
    var out: Float
    var isWaving: Bool
    var isReturning: Bool

    /// What the keeper is doing, or nothing while they are indoors.
    static func state(time: Float, timing: EventTiming) -> LighthouseKeeper? {
        let since = time - timing.since - first
        guard since >= 0 else { return nil }
        let into = since.truncatingRemainder(dividingBy: timing.keeperPeriod)
        let turningBack = walk + timing.keeperWave
        guard into < turningBack + walk else { return nil }
        if into < walk {
            return LighthouseKeeper(out: into / walk, isWaving: false, isReturning: false)
        }
        if into < turningBack {
            return LighthouseKeeper(out: 1, isWaving: true, isReturning: false)
        }
        return LighthouseKeeper(
            out: 1 - (into - turningBack) / walk, isWaving: false, isReturning: true
        )
    }
}
