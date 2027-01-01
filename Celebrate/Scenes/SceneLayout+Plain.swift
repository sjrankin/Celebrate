import simd

extension SceneLayout {
    /// Rolling grassland under a very wide sky, with far mountains.
    static func plain() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.008, 0.012, 0.06], skyHorizon: [0.3, 0.2, 0.28],
            moonDirection: [-0.5, 0.3, -0.81], ambient: [0.25, 0.24, 0.34]
        ), seed: 8)
        scene.ground([0.14, 0.15, 0.06])
        for index in -5...5 {
            let x = Float(index) * 26 + scene.random.float(-8...8)
            let height = scene.random.float(9...20)
            scene.add(.cone, at: [x, -1, scene.random.float(-105 ... -85)],
                      size: [height * 3.2, height, height * 2], color: [0.09, 0.08, 0.16])
        }
        let grasses: [SIMD3<Float>] = [[0.3, 0.27, 0.09], [0.18, 0.22, 0.07], [0.38, 0.3, 0.12]]
        for index in 0..<900 {
            let x = scene.random.float(-55...55)
            let z = scene.random.float(-35...34)
            let height = scene.random.float(0.5...1.5)
            scene.add(.cone, at: [x, 0, z], size: [0.3, height, 0.3],
                      color: grasses[index % grasses.count],
                      lean: scene.random.float(-0.3...0.3))
        }
        // One lone tree and a few boulders.
        scene.leafyTree(at: [-22, 0, -10], height: 12, colors: [[0.1, 0.2, 0.07]])
        for _ in 0..<12 {
            let x = scene.random.float(-40...40)
            let z = scene.random.float(-25...8)
            let size = scene.random.float(0.8...2.6)
            scene.add(.sphere, at: [x, size * 0.2, z], size: [size * 1.4, size, size],
                      color: [0.22, 0.21, 0.23], turn: scene.random.float(0...3))
        }
        scene.lantern(at: [14, 1, 4], color: [1.0, 0.6, 0.25])
        return scene
    }
}
