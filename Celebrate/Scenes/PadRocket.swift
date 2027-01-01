import simd

/// Where the rocket at the launch pad is and what it is doing.
struct PadRocket: Equatable, Sendable {
    /// Seconds of fire and smoke before it leaves the ground.
    static let ignition: Float = 3

    /// Distance from its place on the pad.
    var offset: SIMD3<Float> = .zero
    /// Engine thrust, from 0 to 1.
    var flame: Float = 0
    /// Seconds since the engines lit, while the smoke lasts.
    var sinceIgnition: Float?
    var isRolling = false
    /// False once it has flown out of sight and the next has not arrived.
    var isPresent = true

    /// The launch under way or most recently made at `time`.
    static func latest(
        seed: UInt64, time: Float, timing: EventTiming = .normal
    ) -> Occurrence? {
        .latest(seed: seed, salt: 0x0A57_0001, interval: timing.rocketInterval,
                time: time, since: timing.since)
    }

    static func state(
        seed: UInt64, time: Float, timing: EventTiming = .normal
    ) -> PadRocket {
        guard let launch = latest(seed: seed, time: time, timing: timing) else {
            return PadRocket()
        }
        let t = time - launch.start
        var rocket = PadRocket()
        if t < timing.rollOutStart {
            let flying = max(0, t - ignition)
            rocket.offset.y = 0.8 * flying * flying
            rocket.flame = min(1, t / ignition)
            rocket.sinceIgnition = t
            rocket.isPresent = rocket.offset.y < 90
        } else if t < timing.rollOutStart + timing.rollOutDuration {
            let progress = (t - timing.rollOutStart) / timing.rollOutDuration
            // Rolls in from the side and eases to a stop.
            rocket.offset.x = -45 * pow(1 - progress, 2)
            rocket.isRolling = true
        }
        return rocket
    }
}
