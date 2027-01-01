import simd

extension SceneLayout {
    /// A red barn, silos, a windmill, fields, and fences.
    static func farm() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.01, 0.014, 0.06], skyHorizon: [0.32, 0.17, 0.14],
            moonDirection: [0.5, 0.33, -0.8], moonColor: [1.0, 0.85, 0.6],
            ambient: [0.27, 0.24, 0.28]
        ), seed: 10)
        scene.ground([0.1, 0.14, 0.05])
        scene.house(at: [-15, 0, -12], size: [12, 7, 9], walls: [0.5, 0.07, 0.04],
                    roof: [0.18, 0.16, 0.16], window: [1.0, 0.7, 0.3])
        for x in [-27, -32] as [Float] {
            scene.add(.cylinder, at: [x, 0, -14], size: [4.5, 14, 4.5], color: [0.45, 0.47, 0.5])
            scene.add(.sphere, at: [x, 14, -14], size: [4.5, 3.5, 4.5], color: [0.3, 0.32, 0.36])
        }
        scene.house(at: [19, 0, -10], size: [7, 4.5, 6], walls: [0.62, 0.6, 0.52],
                    roof: [0.16, 0.08, 0.07], window: [1.0, 0.72, 0.35])

        // Windmill.
        scene.add(.cone, at: [32, 0, -20], size: [6, 20, 6], color: [0.22, 0.17, 0.12])
        for blade in 0..<8 {
            let angle = Float(blade) / 8 * 2 * .pi
            scene.add(.box, at: [32 - sin(angle) * 2.6, 15 + cos(angle) * 2.6, -18.4],
                      size: [0.9, 4.2, 0.12], color: [0.6, 0.62, 0.66], lean: angle)
        }

        // Crop rows.
        for row in 0..<9 {
            for plant in 0..<22 {
                let x = 7 + Float(row) * 3.2
                let z = -2 + Float(plant) * 1.4
                scene.add(.sphere, at: [x, 0.35, z], size: [1, 0.8, 1], color: [0.12, 0.3, 0.07])
            }
        }
        // Fence.
        for index in 0..<16 {
            let x = -40 + Float(index) * 2.4
            scene.add(.box, at: [x, 0.9, 8], size: [0.3, 1.8, 0.3], color: [0.4, 0.28, 0.16])
        }
        for y in [0.8, 1.45] as [Float] {
            scene.add(.box, at: [-22, y, 8], size: [36, 0.2, 0.16], color: [0.4, 0.28, 0.16])
        }
        for spot in [[-8, 0], [-5.5, -1], [-6.7, -0.4], [6, -7]] as [SIMD2<Float>] {
            scene.add(.cylinder, at: [spot.x, 1.1, spot.y], size: [2.2, 2.6, 2.2],
                      color: [0.72, 0.55, 0.18], lean: .pi / 2)
        }
        scene.lantern(at: [-2, 3, 2], color: [1.0, 0.62, 0.22])
        scene.add(.cylinder, at: [-2, 0, 2], size: [0.3, 2.2, 0.3], color: [0.15, 0.1, 0.06])
        return scene
    }
}
