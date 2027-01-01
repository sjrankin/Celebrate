/// Layout matches `Vertex` in Shaders.metal.
struct Vertex {
    var position: SIMD4<Float>
    var normal: SIMD4<Float>

    init(_ position: SIMD3<Float>, _ normal: SIMD3<Float>) {
        self.position = SIMD4(position, 1)
        self.normal = SIMD4(normal, 0)
    }
}
