import simd

extension MovingContent {
    /// Radio waves ringing out from `tip`, with lightning crackling off it, in the manner of
    /// an old picture studio's emblem. All of it is see-through light.
    mutating func addBroadcast(from tip: SIMD3<Float>, time: Float) {
        func light(
            _ mesh: MeshKind, at position: SIMD3<Float>, size: SIMD3<Float>,
            color: SIMD3<Float>, lean: Float = 0
        ) {
            glows[mesh, default: []].append(MeshInstance(
                model: .placed(at: position, size: size, lean: lean),
                color: SIMD4(color, 1), options: [Material.twinkle.rawValue, 0, 0, 0]
            ))
        }

        // Circles that grow and fade away, one after another.
        for ring in 0..<3 {
            let age = (time * 0.55 + Float(ring) / 3).truncatingRemainder(dividingBy: 1)
            let width = (1.2 + age * 9) * 2
            let strength = pow(1 - age, 1.6) * 1.1
            light(.ring, at: tip, size: [width, width, 1],
                  color: SIMD3<Float>(0.35, 0.7, 1.0) * strength)
        }

        // Jagged bolts, struck afresh several times a second.
        var random = SeededGenerator(seed: UInt64(max(0, time) * 9) &+ 5)
        for degrees in [20, 160, -15, 195, 55, 125, 90, -45, 225] as [Float] {
            guard random.float(0...1) < 0.8 else { continue }
            let angle = (degrees + random.float(-8...8)) / 180 * .pi
            let along = SIMD3<Float>(cos(angle), sin(angle), 0)
            let aside = SIMD3<Float>(-sin(angle), cos(angle), 0)
            var from = tip
            for joint in 1...5 {
                let side: Float = joint.isMultiple(of: 2) ? -1 : 1
                let to = tip + along * (Float(joint) * 1.7)
                    + aside * (side * random.float(0.3...1.1))
                let step = to - from
                light(.box, at: (from + to) / 2, size: [length(step) + 0.1, 0.2, 0.02],
                      color: [0.09, 0.085, 0.055], lean: atan2(step.y, step.x))
                from = to
            }
        }
    }
}
