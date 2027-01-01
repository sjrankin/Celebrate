import simd

/// A flying saucer dropping by: it looks the place over, then helps itself to two cows.
struct SaucerVisit: Sendable {
    static let duration: Float = 48
    /// Seconds into a visit at which each of its two beams switches on, and how long it stays.
    static let beamStarts: [Float] = [22, 33]
    static let beamDuration: Float = 7

    struct Cow: Sendable {
        var position: SIMD3<Float>
        var turn: Float
        var size: Float = 1
        /// Roll while floating up.
        var lean: Float = 0
        /// Swing of the legs while walking, from -1 to 1.
        var stride: Float = 0
    }

    /// Where the saucer is, if it is here.
    var saucer: SIMD3<Float>?
    /// Foot of the beam on the ground, while it is on.
    var beam: SIMD3<Float>?
    /// The cows in sight.
    var cows: [Cow]

    /// The visit under way or most recently ended at `time`.
    static func latest(
        seed: UInt64, time: Float, timing: EventTiming = .normal
    ) -> Occurrence? {
        .latest(seed: seed, salt: 0x0F0_0002, interval: timing.saucerInterval,
                time: time, since: timing.since)
    }

    /// The two cows a visit takes, drawn from that visit's random numbers.
    static func abductees(of count: Int, using random: inout SeededGenerator) -> [Int] {
        let first = Int.random(in: 0..<count, using: &random)
        let second = (first + 1 + Int.random(in: 0..<(count - 1), using: &random)) % count
        return [first, second]
    }

    static func state(
        seed: UInt64, time: Float, pasture: [SIMD3<Float>], timing: EventTiming = .normal
    ) -> SaucerVisit {
        var cows = pasture.enumerated().map { index, home in
            Cow.grazing(around: home, index: index, seed: seed, time: time)
        }
        guard pasture.count >= 2, var visit = latest(seed: seed, time: time, timing: timing)
        else {
            return SaucerVisit(cows: cows)
        }

        let t = time - visit.start
        let chosen = abductees(of: pasture.count, using: &visit.random)
        // A cow stands still from the moment the beam finds it.
        let caught = zip(chosen, beamStarts).map { cow, beamStart in
            Cow.grazing(around: pasture[cow], index: cow, seed: seed,
                        time: visit.start + beamStart)
        }
        let hover: SIMD3<Float> = [0, 13, 0]
        var result = SaucerVisit(cows: [])

        if t < duration {
            let overFirst = caught[0].position + hover
            let overSecond = caught[1].position + hover
            let path: [(time: Float, spot: SIMD3<Float>)] = [
                (0, [70, 26, -6]), (6, [-16, 28, -8]), (11, [-23, 24, -8]),
                (15, [24, 17, -12]), (18, [28, 16, -10]), (21, overFirst), (30, overFirst),
                (33, overSecond), (41, overSecond), (43, overSecond + [-4, 4, -2]),
                (duration, [-90, 60, -50]),
            ]
            var spot = path[path.count - 1].spot
            if let next = path.firstIndex(where: { $0.time > t }), next > 0 {
                let a = path[next - 1], b = path[next]
                let u = (t - a.time) / (b.time - a.time)
                spot = simd_mix(a.spot, b.spot, SIMD3(repeating: u * u * (3 - 2 * u)))
            }
            // A restless hover.
            result.saucer = spot + [sin(t * 2.1) * 0.35, sin(t * 3.4) * 0.3, 0]
        }

        for (turnIndex, cow) in chosen.enumerated() {
            let since = t - beamStarts[turnIndex]
            if since >= 0 && since < beamDuration {
                cows[cow] = caught[turnIndex]
                cows[cow].stride = 0
                result.beam = cows[cow].position
                let lift = min(1, since / (beamDuration - 0.5))
                let eased = lift * lift * (3 - 2 * lift)
                cows[cow].position.y = eased * 12
                cows[cow].turn += since * 0.9
                cows[cow].lean = sin(since * 2) * 0.35
                // Shrinks away into the hatch.
                cows[cow].size = min(1, max(0, (1 - lift) * 4))
            } else if since >= beamDuration {
                let walked = (t - timing.cowsReturn) / timing.cowsWalk
                if walked < 0 {
                    cows[cow].size = 0
                } else if walked < 1 {
                    // A replacement ambles in from the edge of the field.
                    cows[cow].position.x += (1 - walked) * 40
                    cows[cow].turn = .pi
                    cows[cow].stride = sin(walked * 70)
                }
            }
        }
        result.cows = cows.filter { $0.size > 0 }
        return result
    }
}
