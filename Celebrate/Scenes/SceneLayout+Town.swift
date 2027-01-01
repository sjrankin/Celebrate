import simd

extension SceneLayout {
    /// A main street with shops, houses, and a church steeple.
    static func town() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.008, 0.016, 0.065], skyHorizon: [0.2, 0.14, 0.26],
            ambient: [0.22, 0.23, 0.34]
        ), seed: 9)
        scene.ground([0.07, 0.12, 0.07])
        let walls: [SIMD3<Float>] = [
            [0.45, 0.12, 0.09], [0.55, 0.45, 0.28], [0.16, 0.26, 0.4], [0.5, 0.5, 0.52],
            [0.2, 0.34, 0.22],
        ]
        for (row, z) in ([-8, -22, -36] as [Float]).enumerated() {
            for index in -5...5 where !(row == 1 && abs(index) < 1) {
                let x = Float(index) * 9.5 + scene.random.float(-1.5...1.5)
                // Leave the street through the middle open.
                if abs(x) < 6 { continue }
                let size = SIMD3<Float>(scene.random.float(4.5...6.5),
                                        scene.random.float(3...5.5), 5)
                scene.add(.box, at: [x, size.y / 2, z], size: size,
                          color: walls[(index + 5 + row * 2) % walls.count])
                scene.add(.cone, at: [x, size.y, z], size: [size.x * 1.45, 2.8, size.z * 1.45],
                          color: [0.1, 0.07, 0.08])
                for offset in [-0.26, 0.26] as [Float] {
                    scene.add(.box, at: [x + offset * size.x, size.y * 0.55, z + size.z / 2],
                              size: [1, 1.1, 0.1], color: [1.0, 0.72, 0.32], material: .glow)
                }
            }
        }
        // Church at the end of the street.
        scene.house(at: [0, 0, -28], size: [8, 8, 7], walls: [0.6, 0.58, 0.55],
                    roof: [0.12, 0.09, 0.1], window: [1.0, 0.6, 0.25])
        scene.add(.box, at: [0, 8, -25], size: [3.2, 12, 3.2], color: [0.6, 0.58, 0.55])
        scene.add(.cone, at: [0, 14, -25], size: [4.4, 8, 4.4], color: [0.12, 0.14, 0.2])
        scene.add(.box, at: [0, 0.03, 6], size: [9, 0.06, 56], color: [0.08, 0.08, 0.1])
        for z in [-10, 2, 14] as [Float] {
            for x in [-5.5, 5.5] as [Float] {
                scene.add(.cylinder, at: [x, 0, z], size: [0.3, 4, 0.3], color: [0.08, 0.08, 0.09])
                scene.add(.sphere, at: [x, 4.3, z], size: [0.8, 0.8, 0.8], color: [1.0, 0.8, 0.45],
                          material: .glow)
                scene.lights.append(PointLight(at: [x, 4.3, z], color: [0.9, 0.65, 0.3], reach: 5))
            }
        }
        return scene
    }
}
