/// A firework that stands on the ground and sprays sparks upward.
struct Fountain: Sendable, Equatable {
    static let lifetime: Float = 8

    var position: SIMD3<Float>
    var color: SIMD3<Float>
    var age: Float = 0

    /// How hard it is spraying, from 0 to 1: it builds up and dies away.
    var strength: Float {
        max(0, min(1, age, (Self.lifetime - age) / 2))
    }
}
