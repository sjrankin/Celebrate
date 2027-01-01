import simd

extension SceneLayout {
    /// Lanterns on the river, offerings and incense, and visiting spirits.
    static func ghostFestival() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.006, 0.01, 0.04], skyHorizon: [0.08, 0.16, 0.2],
            ambient: [0.2, 0.24, 0.3]
        ), seed: 36)
        scene.ground([0.01, 0.025, 0.05], material: .water)
        let bank: SIMD3<Float> = [0.08, 0.1, 0.07]
        scene.add(.box, at: [0, 0.2, 14], size: [120, 0.8, 12], color: bank)
        scene.add(.box, at: [0, 0.4, -32], size: [120, 1, 12], color: bank)
        // A temple on the far bank.
        let red: SIMD3<Float> = [0.55, 0.05, 0.03]
        for (width, y) in [(14, 0.8), (10, 5.4), (6, 9.6)] as [(Float, Float)] {
            scene.add(.box, at: [0, y + 1.8, -32], size: [width * 0.8, 3.6, 5], color: red)
            scene.add(.cone, at: [0, y + 3.4, -32], size: [width * 1.5, 1.8, 9],
                      color: [0.08, 0.1, 0.14])
            for x in [-0.22, 0, 0.22] as [Float] {
                scene.add(.box, at: [x * width, y + 1.6, -29.4], size: [width * 0.1, 1.5, 0.1],
                          color: [1.0, 0.65, 0.2], material: .glow)
            }
        }
        scene.lights.append(PointLight(at: [0, 6, -26], color: [1.0, 0.55, 0.2], reach: 8))
        for x in [-40, -30, -20, 20, 30, 40] as [Float] {
            scene.leafyTree(at: [x, 0.8, -33], height: scene.random.float(6...9),
                            colors: [[0.04, 0.12, 0.08]])
        }
        // Offerings on the near bank, with incense.
        let fruit: [SIMD3<Float>] = [[1, 0.5, 0.05], [0.9, 0.9, 0.85], [0.7, 0.1, 0.1]]
        for x in [-14, 14] as [Float] {
            scene.add(.box, at: [x, 2, 13], size: [7, 0.3, 3], color: [0.6, 0.06, 0.04])
            for leg in [-3, 3] as [Float] {
                scene.add(.box, at: [x + leg, 1.2, 13], size: [0.3, 1.4, 2.6], color: red)
            }
            for (index, color) in fruit.enumerated() {
                scene.add(.sphere, at: [x - 2 + Float(index) * 2, 2.5, 13.4], size: [1.1, 0.8, 1.1],
                          color: color)
            }
            scene.add(.sphere, at: [x, 2.5, 12], size: [1.2, 0.9, 1.2], color: [0.6, 0.45, 0.1])
            for stick in [-0.3, 0, 0.3] as [Float] {
                scene.add(.cylinder, at: [x + stick, 2.7, 12], size: [0.07, 1.4, 0.07],
                          color: [0.4, 0.2, 0.15])
                scene.incense.append([x + stick, 4.15, 12])
            }
            scene.add(.cylinder, at: [x - 5, 0, 12], size: [0.25, 3.2, 0.25], color: bank)
            scene.lantern(at: [x - 5, 4, 12], color: [1.0, 0.5, 0.25])
        }
        for _ in 0..<34 {
            scene.floatingLanterns.append([scene.random.float(-45...45), 0,
                                           scene.random.float(-22...4)])
        }
        scene.ghosts = [[-22, 3, -12], [-8, 5, -20], [10, 4, -16], [24, 3, -8]]
        return scene
    }
}
