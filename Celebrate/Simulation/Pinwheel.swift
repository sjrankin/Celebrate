/// A firework wheel on a post, which spins itself round with its own sparks.
struct Pinwheel: Sendable, Equatable {
    static let radius: Float = 1.6
    static let arms = 4

    /// The axle.
    var position: SIMD3<Float>
    var color: SIMD3<Float>
    var age: Float = 0
    /// How far round it has turned.
    var angle: Float = 0

    /// How hard it is burning, from 0 to 1. It lasts as long as a fountain.
    var strength: Float {
        max(0, min(1, age, (Fountain.lifetime - age) / 2))
    }
}
