/// A camera-facing dot of light or falling matter. Layout matches `Sprite` in Shaders.metal.
struct Sprite {
    /// `w` is the radius.
    var position: SIMD4<Float>
    /// Used to draw fast particles as streaks.
    var velocity: SIMD4<Float>
    /// `w` is how much the sprite hides what is behind it; 0 adds pure light.
    var color: SIMD4<Float>

    init(at position: SIMD3<Float>, radius: Float, color: SIMD3<Float>,
         velocity: SIMD3<Float> = .zero, opacity: Float = 0) {
        self.position = SIMD4(position, radius)
        self.velocity = SIMD4(velocity, 0)
        self.color = SIMD4(color, opacity)
    }
}
