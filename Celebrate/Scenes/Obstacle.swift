import simd

/// The ground something solid stands on, seen from above (x and z).
struct Obstacle: Sendable {
    var center: SIMD2<Float>
    /// Half its width and depth. A round one uses only the first.
    var half: SIMD2<Float>
    var isRound: Bool

    static func round(_ center: SIMD2<Float>, radius: Float) -> Obstacle {
        Obstacle(center: center, half: [radius, radius], isRound: true)
    }

    static func box(_ center: SIMD2<Float>, half: SIMD2<Float>) -> Obstacle {
        Obstacle(center: center, half: half, isRound: false)
    }

    /// Whether `point` is on it, or within `margin` of it.
    func covers(_ point: SIMD2<Float>, margin: Float) -> Bool {
        if isRound { return simd_distance(point, center) < half.x + margin }
        let away = simd_abs(point - center)
        return away.x < half.x + margin && away.y < half.y + margin
    }
}
