import simd

/// One lane leading up to the crossing. Its traffic goes straight on, or, from the outer
/// lanes and the cross street, may turn right and be gone.
struct TrafficLane: Sendable {
    static let turnRadius: Float = 3

    /// Where vehicles come into being, out of sight or far off. x and z.
    var start: SIMD2<Float>
    var heading: SIMD2<Float>
    /// How far along the lane the crossing begins.
    var toCrossing: Float
    /// Where a waiting vehicle's middle rests, its nose short of the crossing.
    var toStop: Float { toCrossing - 4 }
    var straightLength: Float
    /// Distance to where a right turn begins, and how much road there is after it.
    var turning: (after: Float, then: Float)?
    /// Whether it moves in the cross street's turn of the signals.
    var isCross: Bool

    static let all: [TrafficLane] = [
        // Up the avenue, away from the viewer.
        TrafficLane(start: [2.25, 48], heading: [0, -1], toCrossing: 50, straightLength: 120,
                    isCross: false),
        TrafficLane(start: [6.75, 48], heading: [0, -1], toCrossing: 50, straightLength: 120,
                    turning: (50.5, 66), isCross: false),
        // Down the avenue, toward the viewer.
        TrafficLane(start: [-2.25, -72], heading: [0, 1], toCrossing: 58, straightLength: 120,
                    isCross: false),
        TrafficLane(start: [-6.75, -72], heading: [0, 1], toCrossing: 58, straightLength: 120,
                    turning: (58.5, 65), isCross: false),
        // The cross street, eastward and westward.
        TrafficLane(start: [-75, -5.5], heading: [1, 0], toCrossing: 65, straightLength: 150,
                    turning: (65.25, 50.5), isCross: true),
        TrafficLane(start: [75, -10.5], heading: [-1, 0], toCrossing: 65, straightLength: 150,
                    turning: (65.25, 58.5), isCross: true),
    ]

    /// Where a vehicle is after going `distance` along the lane, if it is still on the road.
    func place(distance: Float, turnsRight: Bool) -> (position: SIMD3<Float>, turn: Float)? {
        guard distance >= 0 else { return nil }
        var spot = start + heading * distance
        var way = heading
        if turnsRight, let turning, distance > turning.after {
            let right = SIMD2<Float>(-heading.y, heading.x)
            let radius = Self.turnRadius
            let bend = radius * .pi / 2
            let corner = start + heading * turning.after
            let into = distance - turning.after
            if into < bend {
                let angle = into / radius
                spot = corner + right * (radius * (1 - cos(angle)))
                    + heading * (radius * sin(angle))
                way = heading * cos(angle) + right * sin(angle)
            } else {
                guard into - bend <= turning.then else { return nil }
                spot = corner + (right + heading) * radius + right * (into - bend)
                way = right
            }
        } else if distance > straightLength {
            return nil
        }
        return ([spot.x, 0, spot.y], atan2(-way.y, way.x))
    }
}
