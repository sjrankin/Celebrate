import simd

extension Vehicle {
    /// The traffic on the move. Each vehicle stops at a red light and waits behind whatever
    /// is ahead of it. Worked out from the seed and time alone.
    static func traffic(seed: UInt64, time: Float, timing: EventTiming) -> [Vehicle] {
        var result: [Vehicle] = []
        let now = Int(floor(time / TrafficSignal.cycle))
        for (laneIndex, lane) in TrafficLane.all.enumerated() {
            var ahead: TrafficRun?
            // Start far enough back to know who is still waiting in line.
            for cycle in (now - 4)...(now + 2) {
                // Up to two vehicles in each lane in each cycle.
                for half in 0..<2 {
                    let key = (cycle &+ 10) * 64 + laneIndex * 2 + half
                    var random = SeededGenerator(
                        seed: seed ^ (UInt64(bitPattern: Int64(key)) &* 0x9E37_79B9)
                    )
                    // The police car takes a place in one cycle out of several.
                    let isPolice = laneIndex == 0 && half == 0
                        && (cycle - 1) % max(timing.policeCycles, 1) == 0
                    let isEmpty = random.float(0...1) > 0.75
                    let isBus = !isPolice && random.float(0...1) < 0.18
                    let turns = random.float(0...1) < 0.45
                    let paint = paints[Int(random.next() % UInt64(paints.count))]
                    let due = (Float(cycle) + Float(half) / 2) * TrafficSignal.cycle
                        + random.float(0...10)
                    guard isPolice || !isEmpty else { continue }

                    let run = TrafficRun(due: due, isCross: lane.isCross, after: ahead)
                    ahead = run
                    // Buses keep to the straight road.
                    guard let spot = lane.place(
                        distance: lane.toStop + run.offset(at: time),
                        turnsRight: turns && !isBus
                    ) else { continue }
                    result.append(Vehicle(
                        isBus: isBus, isPolice: isPolice,
                        color: isPolice ? [0.025, 0.025, 0.03]
                            : isBus ? [0.85, 0.42, 0.03] : paint,
                        position: spot.position, turn: spot.turn
                    ))
                }
            }
        }
        return result
    }
}
