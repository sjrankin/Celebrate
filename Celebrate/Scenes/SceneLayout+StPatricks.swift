import simd

extension SceneLayout {
    /// Green hills, a rainbow over a pot of gold, and dancing.
    static func stPatricksDay() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.008, 0.02, 0.07], skyHorizon: [0.12, 0.28, 0.24],
            ambient: [0.28, 0.34, 0.32]
        ), seed: 41)
        scene.ground([0.05, 0.22, 0.06])
        let hills: [(Float, Float, Float)] = [(-45, 60, 14), (10, 55, 9), (50, 65, 16)]
        for (x, width, height) in hills {
            scene.add(.sphere, at: [x, 0, -55], size: [width, height, 18], color: [0.05, 0.2, 0.07])
        }
        // The rainbow, coming down into the pot.
        let bands: [SIMD3<Float>] = [[0.9, 0.05, 0.05], [1.0, 0.45, 0.02], [0.95, 0.85, 0.05],
                                     [0.05, 0.7, 0.15], [0.05, 0.35, 0.95], [0.4, 0.1, 0.8]]
        for (band, color) in bands.enumerated() {
            let radius = 20 - Float(band) * 0.6
            for step in 0...150 {
                let angle = Float(step) / 150 * .pi
                scene.add(.sphere, at: [cos(angle) * radius, sin(angle) * radius * 0.65, -30],
                          size: [0.75, 0.75, 0.3], color: color * 0.5, material: .glow)
            }
        }
        // The pot of gold.
        scene.add(.sphere, at: [17, 1.8, -29], size: [4.5, 3.6, 4], color: [0.03, 0.03, 0.035])
        scene.add(.cylinder, at: [17, 3.2, -29], size: [4, 0.5, 3.6], color: [0.05, 0.05, 0.06])
        for index in 0..<26 {
            let angle = Float(index) * 2.4
            let reach = Float(index).squareRoot() * 0.32
            scene.add(.sphere, at: [17 + cos(angle) * reach, 4.4 - reach * 0.5,
                                    -29 + sin(angle) * reach],
                      size: [0.8, 0.45, 0.8], color: [1.0, 0.75, 0.05], material: .twinkle)
        }
        scene.lights.append(PointLight(at: [17, 6, -26], color: [1.2, 0.9, 0.2], reach: 6))
        // Shamrocks.
        for _ in 0..<70 {
            let x = scene.random.float(-40...40)
            let z = scene.random.float(-18...16)
            let size = scene.random.float(0.6...1.1)
            scene.add(.cylinder, at: [x, 0, z], size: [0.12, size, 0.12], color: [0.08, 0.35, 0.1])
            for leaf in 0..<3 {
                let angle = Float(leaf) / 3 * 2 * .pi + .pi / 2
                let spot = SIMD3(x + cos(angle) * size * 0.4, size + sin(angle) * size * 0.4, z)
                scene.add(.heart, at: spot, size: SIMD3(repeating: size * 0.75),
                          color: [0.05, 0.55, 0.12], lean: angle - .pi / 2)
            }
        }
        scene.house(at: [-24, 0, -18], size: [9, 5, 6], walls: [0.65, 0.63, 0.58],
                    roof: [0.35, 0.26, 0.1], window: [1.0, 0.7, 0.3])
        let greens: [SIMD3<Float>] = [[0.03, 0.4, 0.1], [0.1, 0.55, 0.15], [0.02, 0.25, 0.08]]
        scene.dancers += Dancer.ring(8, around: [0, 0, -4], radius: 6, speed: 0.5, coats: greens,
                                     hat: [0.02, 0.3, 0.07])
        for x in [-15, 15] as [Float] {
            scene.post(at: [x, 0, 5], height: 4)
            scene.lantern(at: [x, 5, 5], color: [0.7, 1.0, 0.5])
        }
        scene.lights.append(PointLight(at: [0, 8, 5], color: [0.7, 0.9, 0.6], reach: 9))
        return scene
    }
}
