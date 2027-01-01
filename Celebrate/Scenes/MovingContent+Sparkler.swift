import simd

extension MovingContent {
    /// A burning tip flinging out sparks, thrown afresh many times a second.
    mutating func addSparks(
        at tip: SIMD3<Float>, time: Float, colors: [SIMD3<Float>], size: Float, seed: UInt64
    ) {
        sprites.append(Sprite(at: tip, radius: 0.28 * size, color: [5, 3.8, 1.8]))
        var random = SeededGenerator(seed: UInt64(max(0, time) * 30) &+ seed)
        for index in 0..<36 {
            let direction = random.direction()
            let reach = random.float(0.2...1.1)
            sprites.append(Sprite(
                at: tip + direction * reach * size, radius: 0.07 * size,
                color: colors[index % colors.count] * (1.25 - reach),
                velocity: direction * (9 * size)
            ))
        }
    }
}
