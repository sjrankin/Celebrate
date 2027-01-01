import simd

extension SaucerVisit.Cow {
    /// A cow wandering about its home spot. Worked out from the seed and time alone.
    static func grazing(
        around home: SIMD3<Float>, index: Int, seed: UInt64, time: Float
    ) -> SaucerVisit.Cow {
        /// The patch of grass the cow is headed for on a given leg of its wandering.
        func patch(_ leg: Int) -> SIMD3<Float> {
            var random = SeededGenerator(
                seed: seed &+ UInt64(index + 1) &* 7_919 &+ UInt64(leg + 2) &* 104_729
            )
            return home + [random.float(-4...4), 0, random.float(-3...3)]
        }

        // Each cow has its own unhurried rhythm, so that the herd never moves as one.
        var habits = SeededGenerator(seed: seed ^ (UInt64(index + 1) &* 2_654_435_761))
        let legDuration = habits.float(7...17)
        let walkDuration = legDuration * habits.float(0.3...0.75)
        let stepsPerUnit = habits.float(2.4...3.6)
        let clock = max(0, time) + habits.float(0...40)
        let leg = Int(clock / legDuration)
        let into = clock - Float(leg) * legDuration
        let from = patch(leg - 1), to = patch(leg)
        let progress = min(1, into / walkDuration)
        let eased = progress * progress * (3 - 2 * progress)

        /// The way a cow faces when walking between two spots; its head is along +x.
        func heading(_ start: SIMD3<Float>, _ end: SIMD3<Float>) -> Float {
            atan2(start.z - end.z, end.x - start.x)
        }
        let before = heading(patch(leg - 2), from)
        let turning = (heading(from, to) - before).remainder(dividingBy: 2 * .pi)
        var cow = SaucerVisit.Cow(
            position: simd_mix(from, to, SIMD3(repeating: eased)),
            turn: before + turning * min(1, into)
        )
        // Legs follow the ground covered, so a creature that is not getting anywhere keeps
        // them still.
        let length = distance(from, to)
        let speed = length * 6 * progress * (1 - progress) / walkDuration
        if speed > 0.15 {
            cow.stride = sin(eased * length * stepsPerUnit) * min(1, speed / 0.5)
        }
        return cow
    }
}
