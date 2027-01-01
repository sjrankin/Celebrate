extension SaucerVisit {
    /// Seconds between the stretches of warbling that follow a saucer about.
    private static let warbleSpacing: Float = 3.5
    private static let warbleCount = 13

    /// The sounds of a visit that begin between `start` and `end`: the saucer's warble for as
    /// long as it is about, and each cow taken complaining once or twice.
    static func sounds(
        seed: UInt64, from start: Float, to end: Float, pasture: [SIMD3<Float>],
        timing: EventTiming = .normal
    ) -> [SoundCue] {
        guard pasture.count >= 2, var visit = latest(seed: seed, time: end, timing: timing)
        else { return [] }
        var result: [SoundCue] = []
        let span = start..<end

        for stretch in 0..<warbleCount {
            let time = visit.start + Float(stretch) * warbleSpacing
            guard span.contains(time) else { continue }
            let x = state(
                seed: seed, time: time, pasture: pasture, timing: timing
            ).saucer?.x ?? 0
            result.append(SoundCue(.saucer, x: x, variant: stretch))
        }

        for (cow, beamStart) in zip(
            abductees(of: pasture.count, using: &visit.random), beamStarts
        ) {
            let count = Int.random(in: 1...2, using: &visit.random)
            for moo in 0..<count
            where span.contains(visit.start + beamStart + 0.5 + Float(moo) * 2.4) {
                // The second is a different, fainter cry.
                result.append(SoundCue(
                    .moo, x: pasture[cow].x, volume: moo == 0 ? 1 : 0.7, variant: cow + moo
                ))
            }
        }
        return result
    }
}
