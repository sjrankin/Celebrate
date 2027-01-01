/// One glowing particle from a rocket trail or a burst.
struct Spark: Sendable, Equatable {
    var position: SIMD3<Float>
    var velocity: SIMD3<Float>
    var color: SIMD3<Float>
    var age: Float = 0
    var life: Float
    var size: Float
    var gravity: Float = 6
    var drag: Float = 1.2
    var crackles = false
    /// Sideways speed that swings a spark to and fro, and how fast it swings. Such a spark
    /// leaves a tail, so that the curve of its path can be seen.
    var swerve: SIMD3<Float> = .zero
    var swerveRate: Float = 0
}
