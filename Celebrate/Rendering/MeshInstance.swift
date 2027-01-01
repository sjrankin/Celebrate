import simd

/// One placed, colored copy of a solid. Layout matches `Instance` in Shaders.metal.
struct MeshInstance {
    var model: float4x4
    var color: SIMD4<Float>
    /// `x` is the `Material`.
    var options: SIMD4<Float>
}
