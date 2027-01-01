/// Layout matches `PointLight` in Shaders.metal.
struct PointLight {
    var position: SIMD4<Float>
    var color: SIMD4<Float>

    /// `reach` is the distance at which the light has faded to half.
    init(at position: SIMD3<Float>, color: SIMD3<Float>, reach: Float) {
        self.position = SIMD4(position, reach)
        self.color = SIMD4(color, 0)
    }
}
