import simd

extension SceneLayout {
    /// The festival of colors: a bonfire, dancers, and clouds of bright powder.
    static func holi() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.02, 0.015, 0.09], skyHorizon: [0.5, 0.2, 0.3],
            ambient: [0.5, 0.42, 0.45]
        ), seed: 32)
        scene.ground([0.2, 0.13, 0.1])
        let walls: [SIMD3<Float>] = [[0.8, 0.35, 0.1], [0.75, 0.2, 0.4], [0.15, 0.4, 0.6],
                                     [0.75, 0.6, 0.15]]
        for (index, x) in ([-36, -26, -16, 16, 26, 36] as [Float]).enumerated() {
            scene.house(at: [x, 0, -20], size: [8, 5 + Float(index % 3) * 1.5, 6],
                        walls: walls[index % walls.count], roof: walls[(index + 2) % 4] * 0.6,
                        window: [1.0, 0.8, 0.4])
        }
        // The bonfire.
        for turn in [0.3, 1.35, 2.4] as [Float] {
            scene.add(.cylinder, at: [0, 0.4, -10], size: [0.6, 5, 0.6], color: [0.2, 0.1, 0.05],
                      turn: turn, lean: 0.5)
        }
        scene.add(.cone, at: [0, 0.3, -10], size: [3.4, 6, 3.4], color: [1.0, 0.35, 0.03],
                  material: .twinkle)
        scene.lights.append(PointLight(at: [0, 4, -8], color: [1.4, 0.65, 0.15], reach: 8))
        // Pots heaped with powder.
        let powders: [SIMD3<Float>] = [[1.0, 0.05, 0.45], [1.0, 0.75, 0], [0.05, 0.8, 0.3],
                                       [0.1, 0.4, 1], [0.6, 0.1, 0.9]]
        for (index, color) in powders.enumerated() {
            let x = -8 + Float(index) * 4
            scene.add(.sphere, at: [x, 0.7, 12], size: [2, 1.4, 2], color: [0.45, 0.18, 0.08])
            scene.add(.cone, at: [x, 1.2, 12], size: [1.5, 1.1, 1.5], color: color)
            // Splashes of it on the ground.
            scene.add(.sphere, at: [x * 1.8, 0, 4 + Float(index % 2) * 4], size: [3.5, 0.12, 2.5],
                      color: color * 0.7)
        }
        let white: SIMD3<Float> = [0.92, 0.9, 0.86]
        scene.dancers += Dancer.ring(10, around: [0, 0, -10], radius: 7.5, speed: 0.35,
                                     coats: [white, powders[0], white, powders[1], white],
                                     holding: .powder)
        scene.dancers += Dancer.ring(6, around: [-17, 0, 5], radius: 4, speed: -0.5,
                                     coats: [white, powders[2], powders[3]], holding: .powder)
        scene.dancers += Dancer.ring(6, around: [17, 0, 5], radius: 4, speed: 0.5,
                                     coats: [powders[4], white, powders[0]], holding: .powder)
        scene.powderSpots = [[-17, 4, 5], [-9, 5, -8], [0, 4, 4], [9, 5, -8], [17, 4, 5],
                             [-4, 5, -14], [6, 4, 8]]
        scene.lights.append(PointLight(at: [0, 10, 10], color: [0.8, 0.6, 0.6], reach: 14))
        return scene
    }
}
