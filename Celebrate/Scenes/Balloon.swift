import simd

/// A party balloon tied to the ground.
struct Balloon: Sendable {
    /// Middle of the balloon while it is tied down.
    var position: SIMD3<Float>
    var color: SIMD3<Float>
}
