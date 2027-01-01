import simd

extension Animal {
    /// Seconds a leap takes, and the ambling pace on the ground.
    private static let leap: Float = 0.7
    private static let pace: Float = 2.2
    /// How often it makes for something to get up on.
    private static let climbs: Float = 0.22

    /// A cat's wandering: mostly about the ground, now and then up on something, always going
    /// round what is in the way. Worked out from the seed and time alone.
    func roundsWalk(
        _ rounds: CatRounds, index: Int, seed: UInt64, time: Float
    ) -> SaucerVisit.Cow {
        let ground = rounds.stops.indices.filter { rounds.stops[$0].top.y == 0 }
        let high = rounds.stops.indices.filter { rounds.stops[$0].top.y > 0 }
        var habits = SeededGenerator(seed: seed ^ (UInt64(index + 1) &* 2_654_435_761))
        let spell = habits.float(11...15)
        guard !ground.isEmpty else {
            return SaucerVisit.Cow(position: rounds.stops[0].top, turn: 0)
        }
        let clock = max(0, time) + habits.float(0...40)
        let number = Int(clock / spell)

        /// The stop it means to reach in a given spell.
        func goal(_ number: Int) -> Int {
            var random = SeededGenerator(
                seed: seed &+ UInt64(index + 1) &* 7_919 &+ UInt64(number + 2) &* 104_729
            )
            let wantsUp = random.float(0...1) < Self.climbs && !high.isEmpty
            let choices = wantsUp ? high : ground
            return choices[Int(random.next() % UInt64(choices.count))]
        }
        /// The stages of the journey from one goal to the next: down, along, and up.
        func journey(_ number: Int) -> [(from: SIMD3<Float>, to: SIMD3<Float>, time: Float)] {
            let startIndex = goal(number - 1), endIndex = goal(number)
            guard startIndex != endIndex else { return [] }
            let start = rounds.stops[startIndex], end = rounds.stops[endIndex]
            var stages: [(from: SIMD3<Float>, to: SIMD3<Float>, time: Float)] = []
            if start.top != start.foot { stages.append((start.top, start.foot, Self.leap)) }
            let way = rounds.ways[startIndex][endIndex]
            let length = zip(way, way.dropFirst()).reduce(0) { $0 + distance($1.0, $1.1) }
            // A long way is hurried, so that it is done within the spell.
            let speed = max(Self.pace, length / (spell - 3))
            for (from, to) in zip(way, way.dropFirst()) where distance(from, to) > 0.01 {
                stages.append((from, to, distance(from, to) / speed))
            }
            if end.top != end.foot { stages.append((end.foot, end.top, Self.leap)) }
            return stages
        }
        /// The way it faces going from one point to another; its head is along +x.
        func heading(_ from: SIMD3<Float>, _ to: SIMD3<Float>) -> Float {
            atan2(from.z - to.z, to.x - from.x)
        }

        var into = clock - Float(number) * spell
        var walked: Float = 0
        var walk = SaucerVisit.Cow(position: rounds.stops[goal(number)].top, turn: 0)
        for stage in journey(number) {
            walk.turn = heading(stage.from, stage.to)
            let isLeap = stage.from.y != stage.to.y
            if into >= stage.time {
                into -= stage.time
                if !isLeap { walked += distance(stage.from, stage.to) }
                continue
            }
            let progress = into / stage.time
            walk.position = simd_mix(stage.from, stage.to, SIMD3(repeating: progress))
            if isLeap {
                // An arc through the air, nose up on the way and down on the way back.
                walk.position.y += 5 * progress * (1 - progress)
                let level = simd_length(SIMD2(stage.to.x - stage.from.x,
                                              stage.to.z - stage.from.z))
                let climb = stage.to.y - stage.from.y + 5 * (1 - 2 * progress)
                walk.lean = max(-0.8, min(0.8, atan2(climb, max(level, 0.5))))
            } else {
                walk.stride = sin((walked + distance(stage.from, walk.position)) * 5)
            }
            return walk
        }
        // Resting, still facing the way it last went.
        if journey(number).isEmpty, let last = journey(number - 1).last {
            walk.turn = heading(last.from, last.to)
        }
        return walk
    }
}
