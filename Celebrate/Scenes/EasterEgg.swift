import simd

/// An egg left behind by a wandering rabbit.
struct EasterEgg: Equatable, Sendable {
    /// Only so many lie about; the oldest are tidied away.
    static let limit = 15

    var position: SIMD3<Float>
    var color: SIMD3<Float>
    /// Show time at which it was dropped.
    var dropped: Float

    /// The eggs dropped by `time`. `firstIndex` numbers the first rabbit's wandering.
    static func all(
        seed: UInt64, time: Float, timing: EventTiming, rabbits: [Animal], firstIndex: Int
    ) -> [EasterEgg] {
        guard !rabbits.isEmpty else { return [] }
        let colors: [SIMD3<Float>] = [
            [0.95, 0.25, 0.5], [0.2, 0.55, 0.95], [1.0, 0.75, 0.05], [0.55, 0.3, 0.9],
        ]
        var random = SeededGenerator(seed: seed ^ 0x0E66_0003)
        var result: [EasterEgg] = []
        var next = timing.since + random.float(timing.eggInterval)
        while next <= time {
            let which = Int(random.next() % UInt64(rabbits.count))
            let rabbit = rabbits[which]
            let walk = rabbit.walk(index: firstIndex + which, seed: seed, time: next)
            let forward = SIMD3<Float>(cos(walk.turn), 0, -sin(walk.turn))
            result.append(EasterEgg(
                position: walk.position - forward * (1.4 * rabbit.size),
                color: colors[result.count % colors.count], dropped: next
            ))
            next += random.float(timing.eggInterval)
        }
        return Array(result.suffix(limit))
    }
}
