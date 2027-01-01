/// A shell on its way up.
struct Rocket: Sendable {
    var position: SIMD3<Float>
    var velocity: SIMD3<Float>
    var color: SIMD3<Float>
    var style: FireworkStyle
    /// Seconds left until it bursts.
    var fuse: Float
    /// Set for the shells that write a message.
    var message: MessageShell?
}
