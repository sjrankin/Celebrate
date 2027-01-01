/// The sky and general light of a scene.
struct Atmosphere: Sendable {
    var skyTop: SIMD3<Float>
    var skyHorizon: SIMD3<Float>
    var moonDirection: SIMD3<Float> = [-0.45, 0.38, -0.8]
    var moonColor: SIMD3<Float> = [0.7, 0.75, 0.9]
    var ambient: SIMD3<Float>
    /// Whether the moon and stars are out.
    var showsMoonAndStars = true
}
