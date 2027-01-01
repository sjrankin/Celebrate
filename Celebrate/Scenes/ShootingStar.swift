import simd

/// A meteor streaking down across the far sky.
struct ShootingStar: Sendable {
    static let lifetime: Float = 1.4

    /// Where its head is, and the way it is going.
    var head: SIMD3<Float>
    var direction: SIMD3<Float>
    /// Seconds since it appeared.
    var age: Float

    /// The one in the sky at `time`, if any. Narrow views have them closer to the middle.
    static func current(
        seed: UInt64, time: Float, timing: EventTiming, aspect: Float
    ) -> ShootingStar? {
        guard var appearance = Occurrence.latest(
            seed: seed, salt: 0x5740_0005, interval: timing.shootingStarInterval,
            time: time, since: timing.since
        ) else { return nil }
        let age = time - appearance.start
        guard age < lifetime else { return nil }
        let spread = min(1, aspect / (16 / 9))
        // Heading inward from whichever side it begins on.
        let side: Float = appearance.random.next().isMultiple(of: 2) ? -1 : 1
        let start = SIMD3<Float>(
            side * appearance.random.float(25...95) * spread,
            appearance.random.float(62...86), -120
        )
        let direction = simd_normalize(SIMD3<Float>(
            -side * appearance.random.float(0.75...1), -appearance.random.float(0.25...0.6), 0
        ))
        return ShootingStar(
            head: start + direction * (55 * spread + 15) * age, direction: direction, age: age
        )
    }
}
