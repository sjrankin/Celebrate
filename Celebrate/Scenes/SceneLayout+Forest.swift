import simd

extension SceneLayout {
    /// A moonlit clearing with a campfire, deep among tall trees.
    static func forest() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.006, 0.016, 0.05], skyHorizon: [0.06, 0.18, 0.2],
            moonDirection: [0.42, 0.36, -0.83], ambient: [0.16, 0.24, 0.26]
        ), seed: 7)
        scene.ground([0.04, 0.1, 0.05])
        let greens: [SIMD3<Float>] = [[0.04, 0.2, 0.08], [0.08, 0.26, 0.1], [0.03, 0.15, 0.1]]
        for index in 0..<260 {
            let x = scene.random.float(-70...70)
            let z = scene.random.float(-55...18)
            // The clearing, and a path to it from the viewer.
            if (x * x / 320 + z * z / 200 < 1) || (abs(x) < 9 && z > 0) { continue }
            let height = scene.random.float(5...12)
            if index.isMultiple(of: 4) {
                scene.leafyTree(at: [x, 0, z], height: height * 0.8, colors: greens)
            } else {
                scene.pine(at: [x, 0, z], height: height, snow: false)
            }
        }
        // Campfire.
        for index in 0..<10 {
            let angle = Float(index) / 10 * 2 * .pi
            scene.add(.sphere, at: [cos(angle) * 1.8, 0.2, 2 + sin(angle) * 1.8],
                      size: [0.8, 0.6, 0.8], color: [0.3, 0.3, 0.32])
        }
        scene.add(.cone, at: [0, 0.2, 2], size: [1.8, 2.8, 1.8], color: [1.0, 0.35, 0.03],
                  material: .twinkle)
        scene.add(.cone, at: [0, 0.2, 2.4], size: [1, 1.8, 1], color: [1.0, 0.7, 0.1],
                  material: .glow)
        for turn in [0.5, 2.6] as [Float] {
            scene.add(.cylinder, at: [0, 0.35, 2], size: [0.45, 3, 0.45],
                      color: [0.2, 0.1, 0.05], turn: turn, lean: .pi / 2)
        }
        scene.lights.append(PointLight(at: [0, 2.5, 3], color: [1.4, 0.6, 0.15], reach: 7))
        return scene
    }
}
