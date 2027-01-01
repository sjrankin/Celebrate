import simd

/// A songbird or an owl. It moves between its perches, the forest floor, and far away.
struct Bird: Sendable {
    enum Kind: Sendable {
        case songbird, owl
    }

    /// Where a bird can be between flights.
    enum Place: Equatable, Sendable {
        case perch(SIMD3<Float>), ground(SIMD3<Float>), away(SIMD3<Float>)

        var position: SIMD3<Float> {
            switch self {
            case .perch(let spot), .ground(let spot), .away(let spot): spot
            }
        }
    }

    /// A bird as it is at one moment.
    struct Pose: Sendable {
        var position: SIMD3<Float>
        var turn: Float
        /// How far the wings are raised, when spread.
        var flap: Float
        var isFlying: Bool
        var isPecking: Bool
    }

    private static let speed: Float = 15

    var kind: Kind
    var color: SIMD3<Float>
    var perches: [SIMD3<Float>]
    /// Empty for birds that never come down.
    var floor: [SIMD3<Float>]

    /// What it is doing, or nothing while it is out of sight. Worked out from the seed and
    /// time alone.
    func pose(index: Int, seed: UInt64, time: Float) -> Pose? {
        var habits = SeededGenerator(seed: seed ^ (UInt64(index + 1) &* 0xB17D_0000_0001))
        // Owls stay put far longer.
        let spell = kind == .owl ? habits.float(24...40) : habits.float(8...16)
        let clock = max(0, time) + habits.float(0...60)
        let number = Int(clock / spell)
        let into = clock - Float(number) * spell

        func place(_ number: Int) -> Place {
            var random = SeededGenerator(
                seed: seed &+ UInt64(index + 1) &* 15_485_863 &+ UInt64(number + 2) &* 32_452_843
            )
            let choice = random.float(0...1)
            if choice < (kind == .owl ? 0.08 : 0.22) {
                let side: Float = random.next() % 2 == 0 ? -1 : 1
                return .away([side * random.float(85...100), random.float(18...32),
                              random.float(-30...0)])
            }
            if !floor.isEmpty && choice < 0.72 {
                return .ground(floor[Int(random.next() % UInt64(floor.count))])
            }
            return .perch(perches[Int(random.next() % UInt64(perches.count))])
        }
        let from = place(number - 1), to = place(number)
        let start = from.position, end = to.position
        let length = distance(start, end)
        // A long flight is hurried, to be over within the spell.
        let duration = min(spell - 1, length / (kind == .owl ? Self.speed * 0.7 : Self.speed))

        /// Its head is along +x.
        func heading(_ a: SIMD3<Float>, _ b: SIMD3<Float>) -> Float { atan2(a.z - b.z, b.x - a.x) }
        if into < duration && length > 0.1 {
            let progress = into / duration
            var position = simd_mix(start, end, SIMD3(repeating: progress))
            position.y += sin(progress * .pi) * min(5, length * 0.18)
            return Pose(position: position, turn: heading(start, end),
                        flap: sin(into * (kind == .owl ? 9 : 22)) * 0.8,
                        isFlying: true, isPecking: false)
        }
        if case .away = to { return nil }
        var pose = Pose(position: end, turn: length > 0.1 ? heading(start, end) : -.pi / 2,
                        flap: 0, isFlying: false, isPecking: false)
        // Owls turn to face whoever is watching.
        if kind == .owl { pose.turn = -.pi / 2 }
        if case .ground = to {
            // Little hops out and back, and a peck now and then.
            let rest = into - duration
            let stroll = sin(rest * 0.9) * 0.9
            pose.position.x += stroll
            pose.position.y += abs(sin(rest * 7)) * 0.18 * abs(cos(rest * 0.9))
            pose.turn = cos(rest * 0.9) >= 0 ? 0 : .pi
            pose.isPecking = sin(rest * 2.3 + Float(index)) > 0.6
        }
        return pose
    }
}
