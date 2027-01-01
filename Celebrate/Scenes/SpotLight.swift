import simd

/// A narrow shaft of light that falls on whatever lies along it.
struct SpotLight: Sendable {
    var position: SIMD3<Float>
    /// A unit vector along the middle of the shaft.
    var direction: SIMD3<Float>
    var color: SIMD3<Float>
}
