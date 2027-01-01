import simd

extension Array where Element == Sprite {
    /// Petals letting go of the crowns above `sources` and wafting down to the ground.
    mutating func appendPetals(from sources: [SIMD3<Float>], time: Float) {
        var random = SeededGenerator(seed: 47)
        let colors: [SIMD3<Float>] = [[0.95, 0.55, 0.7], [1, 0.75, 0.82]]
        for source in sources {
            for index in 0..<16 {
                let spread = SIMD3<Float>(
                    random.float(-2.6...2.6), random.float(-0.3...0.8), random.float(-2...2)
                )
                let phase = random.float(0...1)
                let duration = random.float(5...9)
                // Each falls, then another takes its place.
                let age = (time / duration + phase).truncatingRemainder(dividingBy: 1)
                let start = source + spread
                let sway = sin(age * 11 + phase * 40)
                let position = SIMD3<Float>(
                    start.x + sway * 0.9 + age * 2.4,
                    start.y * (1 - age) + 0.1,
                    start.z + cos(age * 9 + phase * 23) * 0.6
                )
                append(Sprite(at: position, radius: 0.16, color: colors[index % 2], opacity: 0.9))
            }
        }
    }
}
