import simd

/// Per-frame values. Layout matches `Uniforms` in Shaders.metal.
struct Uniforms {
    var viewProjection: float4x4
    var inverseViewProjection: float4x4
    var cameraPosition: SIMD4<Float>
    var cameraRight: SIMD4<Float>
    var cameraUp: SIMD4<Float>
    var skyTop: SIMD4<Float>
    var skyHorizon: SIMD4<Float>
    var moonDirection: SIMD4<Float>
    var moonColor: SIMD4<Float>
    var ambient: SIMD4<Float>
    /// Time in seconds, light count, output width, output height.
    var options: SIMD4<Float>
    /// Where the words' reflection goes, in screen height: the water line, the height in the
    /// sky that lands on it, and how much the image is squashed.
    var mirror: SIMD4<Float>
    /// A shaft of light, such as a lighthouse's. Black when there is none.
    var spotPosition: SIMD4<Float> = .zero
    var spotDirection: SIMD4<Float> = .zero
    var spotColor: SIMD4<Float> = .zero
}
