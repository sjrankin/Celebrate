/// One point of a message. It bursts out of a shell, falls into its place in the words,
/// glows there, then carries on down and burns out.
struct Ember: Sendable {
    var burstPosition: SIMD3<Float>
    /// Velocity the burst gave it.
    var burstVelocity: SIMD3<Float>
    var target: SIMD3<Float>
    var position: SIMD3<Float>
    var velocity: SIMD3<Float>
    /// Color of the shell it came from.
    var shellColor: SIMD3<Float>
    /// Color it takes on as part of the words.
    var color: SIMD3<Float>
    var age: Float = 0
    /// Age at which it settles into place.
    var arrival: Float
    /// Age at which it lets go and starts to fall again.
    var release: Float
    /// How long it keeps glowing after letting go.
    var fallLife: Float
    /// Random offset so that embers do not flicker in step.
    var phase: Float

    /// Time spent flying outward before gravity takes over.
    static let burstTime: Float = 0.7
    /// How quickly the air slows the burst.
    static let burstDrag: Float = 3

    var isSpent: Bool { age > release + fallLife }

    /// Still on its way into the words, or holding its place in them.
    var isShowing: Bool { age < release }
}
