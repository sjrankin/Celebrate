import simd

/// Someone on their feet at a festival: dancing round a ring, or carrying on in one place.
struct Dancer: Sendable {
    enum Holding: Sendable {
        case nothing, stein, parcel, powder, ribbon
    }

    /// The middle of the ring, or where they stand.
    var center: SIMD3<Float>
    var radius: Float = 0
    /// Where round the ring they start, in radians.
    var phase: Float = 0
    /// Radians a second round the ring.
    var speed: Float = 0
    /// Which way someone standing faces; 0 is +x.
    var turn: Float = -.pi / 2
    var coat: SIMD3<Float>
    var hat: SIMD3<Float>?
    var holding = Holding.nothing

    func place(at time: Float) -> (position: SIMD3<Float>, turn: Float) {
        guard radius > 0 else { return (center, turn) }
        let angle = phase + speed * time
        let way: Float = speed < 0 ? -1 : 1
        let position = center + [cos(angle) * radius, 0, sin(angle) * radius]
        return (position, atan2(-cos(angle) * way, -sin(angle) * way))
    }

    /// A ring of dancers in the given colors, evenly spaced.
    static func ring(
        _ count: Int, around center: SIMD3<Float>, radius: Float, speed: Float,
        coats: [SIMD3<Float>], hat: SIMD3<Float>? = nil, holding: Holding = .nothing
    ) -> [Dancer] {
        (0..<count).map { index in
            Dancer(center: center, radius: radius, phase: Float(index) / Float(count) * 2 * .pi,
                   speed: speed, coat: coats[index % coats.count], hat: hat, holding: holding)
        }
    }
}
