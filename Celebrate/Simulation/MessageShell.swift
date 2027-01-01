/// The part of a message that one rocket carries.
struct MessageShell: Sendable {
    /// Where this shell's embers end up.
    var targets: [SIMD3<Float>] = []
    var colors: [SIMD3<Float>] = []
    /// Show time at which the words are complete.
    var formedTime: Float
}
