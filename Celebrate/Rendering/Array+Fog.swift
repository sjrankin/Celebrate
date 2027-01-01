import simd

extension Array where Element == Sprite {
    /// Banks of mist creeping along the ground.
    mutating func appendFog(time: Float) {
        var random = SeededGenerator(seed: 63)
        for _ in 0..<420 {
            let x = random.float(-55...55)
            let lift = random.float(0...0.5)
            let z = random.float(-40...14)
            let phase = random.float(0...(2 * .pi))
            let radius = random.float(1.2...2.4)
            // Drifts sideways and comes back in from the far edge.
            var drifted = (x + 55 + time * 0.6).truncatingRemainder(dividingBy: 110)
            if drifted < 0 { drifted += 110 }
            let opacity: Float = 0.045
            append(Sprite(
                // Held clear of the ground, which would otherwise cut each puff off flat.
                at: [drifted - 55, radius + lift + sin(time * 0.4 + phase) * 0.15, z],
                radius: radius, color: SIMD3<Float>(0.3, 0.45, 0.4) * opacity, opacity: opacity
            ))
        }
    }
}
