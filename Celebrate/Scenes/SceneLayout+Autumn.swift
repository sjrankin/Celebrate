import simd

extension SceneLayout {
    /// Turning leaves, hay bales, and a barn.
    static func autumn() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.015, 0.012, 0.05], skyHorizon: [0.32, 0.13, 0.05],
            moonDirection: [0.5, 0.25, -0.8], moonColor: [1.0, 0.65, 0.3],
            ambient: [0.3, 0.22, 0.2]
        ), seed: 5)
        scene.ground([0.2, 0.12, 0.04])
        let leaves: [SIMD3<Float>] = [[0.8, 0.22, 0.04], [0.9, 0.5, 0.05], [0.55, 0.08, 0.04]]
        for _ in 0..<34 {
            let x = scene.random.float(-55...55)
            let z = scene.random.float(-42...0)
            if abs(x) < 16 && z > -20 { continue }
            scene.leafyTree(at: [x, 0, z], height: scene.random.float(6...11), colors: leaves)
        }
        scene.house(at: [0, 0, -18], size: [12, 7, 8], walls: [0.4, 0.07, 0.05],
                    roof: [0.14, 0.1, 0.09], window: [1.0, 0.7, 0.3])
        for spot in [[-10, -2], [-7, -3], [-8.5, -2.5], [11, 0], [14, -2]] as [SIMD2<Float>] {
            scene.add(.cylinder, at: [spot.x, 1.1, spot.y], size: [2.2, 2.6, 2.2],
                      color: [0.75, 0.55, 0.15], lean: .pi / 2)
        }
        for _ in 0..<22 {
            let x = scene.random.float(-20...20)
            let z = scene.random.float(2...14)
            let size = scene.random.float(0.8...1.8)
            scene.add(.sphere, at: [x, size * 0.4, z], size: [size, size * 0.8, size],
                      color: [0.95, 0.38, 0.02])
            scene.add(.cylinder, at: [x, size * 0.75, z], size: [0.18, 0.4, 0.18],
                      color: [0.2, 0.25, 0.05])
        }
        for x in [-15, 15] as [Float] {
            scene.lantern(at: [x, 3, 4], color: [1.0, 0.6, 0.2])
            scene.add(.cylinder, at: [x, 0, 4], size: [0.3, 2.2, 0.3], color: [0.15, 0.1, 0.06])
        }
        return scene
    }
}
