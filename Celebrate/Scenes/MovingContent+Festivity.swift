import simd

extension MovingContent {
    /// Puffs of colored powder, each swelling and fading where it was thrown.
    mutating func addPowder(around spots: [SIMD3<Float>], time: Float) {
        let colors: [SIMD3<Float>] = [
            [1.0, 0.05, 0.45], [1.0, 0.75, 0.0], [0.05, 0.8, 0.3], [0.1, 0.4, 1.0],
            [0.6, 0.1, 0.9], [1.0, 0.35, 0.0],
        ]
        for (index, spot) in spots.enumerated() {
            let clock = time / 2.4 + Float(index) * 0.37
            let age = clock - floor(clock)
            var random = SeededGenerator(
                seed: UInt64(index + 1) &* 977 &+ UInt64(max(0, clock))
            )
            let color = colors[Int(random.next() % UInt64(colors.count))]
            let opacity = (1 - age) * 0.55
            for _ in 0..<46 {
                let direction = random.direction() * random.float(0.4...1)
                let spread = 0.4 + age.squareRoot() * 3.2
                sprites.append(Sprite(
                    at: spot + direction * spread + [0, age * 1.2, 0],
                    radius: 0.25 + age * 0.45, color: color * (opacity * 1.3), opacity: opacity
                ))
            }
        }
    }

    /// Thin threads of smoke rising from burning incense.
    mutating func addSmoke(from tips: [SIMD3<Float>], time: Float) {
        for (index, tip) in tips.enumerated() {
            sprites.append(Sprite(at: tip, radius: 0.14, color: [3, 0.8, 0.15]))
            for puff in 0..<12 {
                let age = (time * 0.3 + Float(puff) / 12 + Float(index) * 0.23)
                    .truncatingRemainder(dividingBy: 1)
                let sway = sin(age * 7 + time + Float(index)) * age * 0.8
                sprites.append(Sprite(
                    at: tip + [sway, age * 5, 0], radius: 0.15 + age * 0.4,
                    color: SIMD3(repeating: 0.5) * ((1 - age) * 0.3), opacity: (1 - age) * 0.25
                ))
            }
        }
    }

    /// Paper lanterns set afloat, drifting down the water and bobbing.
    mutating func addFloatingLanterns(
        _ lanterns: [SIMD3<Float>], time: Float, into solids: inout SceneLayout
    ) {
        for (index, start) in lanterns.enumerated() {
            let x = (start.x + time * 0.5 + 45).truncatingRemainder(dividingBy: 90) - 45
            let bob = sin(time * 1.4 + Float(index)) * 0.08
            let spot = SIMD3(x, bob, start.z + sin(time * 0.2 + Float(index) * 2))
            solids.add(.box, at: spot + [0, 0.15, 0], size: [1.4, 0.2, 1.4],
                       color: [0.25, 0.12, 0.05])
            let paper: SIMD3<Float> = index % 3 == 0 ? [1.0, 0.35, 0.4] : [1.0, 0.62, 0.22]
            solids.add(.rounded, at: spot + [0, 0.8, 0], size: [0.9, 1.1, 0.9], color: paper,
                       material: .glow)
        }
    }
}
