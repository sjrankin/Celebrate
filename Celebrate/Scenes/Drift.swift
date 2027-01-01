/// A mound of snow: half an ellipsoid poking out of the ground.
struct Drift: Sendable {
    var center: SIMD3<Float>
    var radius: SIMD3<Float>

    /// The height of its surface over a spot, or 0 beside it.
    func height(x: Float, z: Float) -> Float {
        let across = (x - center.x) / radius.x, deep = (z - center.z) / radius.z
        let inside = 1 - across * across - deep * deep
        return inside > 0 ? max(0, center.y + radius.y * inside.squareRoot()) : 0
    }
}
