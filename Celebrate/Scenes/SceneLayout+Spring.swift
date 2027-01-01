import simd

extension SceneLayout {
    /// Cherry blossoms around a pagoda.
    static func spring() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.015, 0.015, 0.08], skyHorizon: [0.28, 0.12, 0.25],
            moonColor: [1.0, 0.85, 0.85], ambient: [0.28, 0.22, 0.32]
        ), seed: 3)
        scene.ground([0.07, 0.17, 0.08])
        let blossoms: [SIMD3<Float>] = [[1.0, 0.55, 0.7], [1.0, 0.72, 0.82], [0.95, 0.42, 0.62]]
        let spots: [SIMD3<Float>] = [
            [-24, 0, -4], [-14, 0, -14], [-33, 0, -20], [15, 0, -13], [25, 0, -3],
            [35, 0, -18], [-44, 0, -30], [44, 0, -32], [-10, 0, -30], [12, 0, -32],
        ]
        for spot in spots {
            scene.leafyTree(at: spot, height: scene.random.float(8...12), colors: blossoms)
        }
        for tier in 0..<5 {
            let t = Float(tier)
            let width = 8 - t * 1.1
            scene.add(.box, at: [0, t * 3 + 1.2, -18], size: [width * 0.7, 2.4, width * 0.7],
                      color: [0.45, 0.08, 0.06])
            scene.add(.cone, at: [0, t * 3 + 2.3, -18], size: [width * 1.4, 1.5, width * 1.4],
                      color: [0.08, 0.1, 0.14])
            scene.add(.box, at: [0, t * 3 + 1.2, -18 + width * 0.36], size: [width * 0.3, 1, 0.1],
                      color: [1.0, 0.7, 0.3], material: .glow)
        }
        scene.lights.append(PointLight(at: [0, 7, -10], color: [1.0, 0.6, 0.3], reach: 6))
        for x in [-18, -9, 9, 18] as [Float] {
            scene.add(.cylinder, at: [x, 0, 6], size: [0.3, 2.4, 0.3], color: [0.12, 0.09, 0.07])
            scene.lantern(at: [x, 3.2, 6], color: [1.0, 0.55, 0.45])
        }
        return scene
    }
}
