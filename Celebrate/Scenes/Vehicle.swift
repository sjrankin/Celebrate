import simd

/// A car or bus on or beside the road, as it is at one moment.
struct Vehicle: Sendable {
    static let speed: Float = 9

    var isBus = false
    var isPolice = false
    var isParked = false
    var color: SIMD3<Float>
    var position: SIMD3<Float>
    /// Turns its nose (+x) the way it is going.
    var turn: Float

    var length: Float { isBus ? 7 : 4 }
    static let width: Float = 2.1

    static let paints: [SIMD3<Float>] = [
        [0.75, 0.04, 0.03], [0.04, 0.2, 0.65], [0.8, 0.8, 0.82], [0.05, 0.4, 0.2],
        [0.9, 0.55, 0.02], [0.3, 0.06, 0.4],
    ]

    /// Those left at the curbs, clear of the crossing.
    static let parked: [Vehicle] = {
        let curb: [(x: Float, z: Float, isBus: Bool)] = [
            (-10, 20, false), (-10, 5, false), (-10, -24, true), (10, 22, false),
            (10, 13, false), (10, 2, false), (10, -20, false), (-10, -34, false),
        ]
        return curb.enumerated().map { index, spot in
            Vehicle(
                isBus: spot.isBus, isParked: true,
                color: spot.isBus ? [0.1, 0.35, 0.6] : paints[(index + 2) % paints.count],
                position: [spot.x, 0, spot.z], turn: .pi / 2
            )
        }
    }()
}
