import simd

extension SceneLayout {
    /// A garden party with a giant cake, balloons, and presents.
    static func birthday() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.015, 0.012, 0.07], skyHorizon: [0.24, 0.14, 0.34],
            ambient: [0.27, 0.24, 0.36]
        ), seed: 13)
        scene.ground([0.08, 0.15, 0.09])
        let party: [SIMD3<Float>] = [
            [1.0, 0.2, 0.25], [1.0, 0.75, 0.1], [0.2, 0.65, 1.0], [0.35, 0.9, 0.35],
            [0.8, 0.3, 1.0],
        ]

        // The cake, three tiers with candles.
        let tiers: [(width: Float, base: Float)] = [(11, 0.6), (8, 3.4), (5, 6.2)]
        scene.add(.cylinder, at: [0, 0, -6], size: [13, 0.6, 13], color: [0.6, 0.62, 0.68])
        for tier in tiers {
            scene.add(.cylinder, at: [0, tier.base, -6], size: [tier.width, 2.8, tier.width],
                      color: [0.9, 0.55, 0.62])
            scene.add(.sphere, at: [0, tier.base + 2.8, -6],
                      size: [tier.width * 1.04, 0.7, tier.width * 1.04], color: [0.95, 0.9, 0.82])
        }
        // The greeting, in blue frosting on the side that faces the viewer.
        let icing: SIMD3<Float> = [0.04, 0.12, 0.75]
        scene.pipe("Happy", around: [0, 0, -6], radius: 4.04, baseline: 4.3, height: 1.4,
                   color: icing)
        scene.pipe("Birthday", around: [0, 0, -6], radius: 5.54, baseline: 1.35, height: 1.5,
                   color: icing)
        // A sparkler stands in the middle of the top.
        scene.add(.cylinder, at: [0, 9.3, -6], size: [0.14, 2.6, 0.14], color: [0.55, 0.55, 0.6])
        scene.add(.cylinder, at: [0, 10.5, -6], size: [0.24, 1.4, 0.24],
                  color: [0.25, 0.2, 0.18])
        scene.sparkler = [0, 12, -6]
        for index in 0..<7 {
            let angle = Float(index) / 7 * 2 * .pi
            let spot = SIMD3<Float>(cos(angle) * 1.8, 9.2, -6 + sin(angle) * 1.8)
            scene.add(.cylinder, at: spot, size: [0.25, 1.6, 0.25],
                      color: party[index % party.count])
            scene.add(.cone, at: spot + [0, 1.6, 0], size: [0.4, 0.8, 0.4],
                      color: [1.0, 0.7, 0.15], material: .twinkle)
        }
        scene.lights.append(PointLight(at: [0, 12, -3], color: [1.0, 0.65, 0.3], reach: 7))

        // Balloon bunches.
        for x in [-30, -19, 19, 30] as [Float] {
            for index in 0..<7 {
                let spot = SIMD3<Float>(
                    x + scene.random.float(-2.5...2.5), scene.random.float(5...10),
                    -8 + scene.random.float(-2...2)
                )
                scene.balloons.append(Balloon(position: spot, color: party[index % party.count]))
            }
            scene.lights.append(PointLight(at: [x, 4, -2], color: [0.7, 0.5, 0.6], reach: 5))
        }
        // Presents.
        for x in [-14, -10.5, -7.5, 8, 11.5, 15] as [Float] {
            let size = scene.random.float(1.6...2.8)
            let z = scene.random.float(0...6)
            let color = party.randomElement(using: &scene.random) ?? [1, 1, 1]
            scene.add(.box, at: [x, size / 2, z], size: [size, size, size], color: color)
            scene.add(.box, at: [x, size / 2, z], size: [size * 0.18, size * 1.04, size * 1.04],
                      color: [0.95, 0.9, 0.7])
            scene.add(.sphere, at: [x, size + 0.2, z], size: [0.8, 0.5, 0.8],
                      color: [0.95, 0.9, 0.7])
        }
        for x in [-36, 36] as [Float] { scene.post(at: [x, 0, 8], height: 9) }
        scene.lights(from: [-36, 9, 8], to: [0, 10, -16], colors: party, count: 36)
        scene.lights(from: [0, 10, -16], to: [36, 9, 8], colors: party, count: 36)
        return scene
    }
}
