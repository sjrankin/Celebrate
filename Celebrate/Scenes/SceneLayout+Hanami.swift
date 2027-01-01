import simd

extension SceneLayout {
    /// Blossom viewing: picnic mats under cherry trees, strung with paper lanterns.
    static func hanami() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.008, 0.016, 0.075], skyHorizon: [0.16, 0.14, 0.32],
            moonDirection: [0.3, 0.4, -0.87], ambient: [0.3, 0.26, 0.38]
        ), seed: 15)
        scene.ground([0.09, 0.16, 0.08])
        let blossoms: [SIMD3<Float>] = [[1.0, 0.62, 0.76], [1.0, 0.8, 0.86], [0.96, 0.5, 0.68]]
        for (row, z) in ([-6, -17, -30] as [Float]).enumerated() {
            for index in -4...4 {
                let x = Float(index) * 11 + Float(row % 2) * 5.5 + scene.random.float(-2...2)
                if row == 0 && abs(x) < 15 { continue }
                scene.leafyTree(at: [x, 0, z + scene.random.float(-2...2)],
                                height: scene.random.float(7...10.5), colors: blossoms)
            }
        }
        // Picnic mats with lunch boxes.
        let mats: [SIMD3<Float>] = [[0.1, 0.25, 0.65], [0.65, 0.08, 0.08], [0.12, 0.4, 0.25]]
        let spots: [SIMD2<Float>] = [[-15, 6], [-6, 0], [6, 8], [15, 1], [-4, 14], [23, 9]]
        for (index, spot) in spots.enumerated() {
            let turn = scene.random.float(-0.5...0.5)
            scene.add(.box, at: [spot.x, 0.08, spot.y], size: [6, 0.14, 4.5],
                      color: mats[index % mats.count], turn: turn)
            for offset in [-1.1, 0.3, 1.5] as [Float] {
                scene.add(.box, at: [spot.x + offset, 0.4, spot.y + offset * 0.3],
                          size: [0.9, 0.5, 0.9], color: [0.12, 0.03, 0.03], turn: turn)
                scene.add(.sphere, at: [spot.x + offset, 0.72, spot.y + offset * 0.3],
                          size: [0.55, 0.35, 0.55], color: [0.95, 0.85, 0.7])
            }
        }
        // Rows of lanterns on cords.
        for side in [-1, 1] as [Float] {
            for z in [-4, 4, 12] as [Float] {
                scene.post(at: [side * 20, 0, z], height: 6)
            }
            for index in 0..<9 {
                scene.lantern(at: [side * 20, 5 - sin(Float(index % 4) / 4 * .pi) * 0.5,
                                   -4 + Float(index) * 2],
                              color: index.isMultiple(of: 2) ? [1.0, 0.3, 0.22] : [1.0, 0.82, 0.62],
                              lit: index % 3 == 1)
            }
        }
        // A red gate at the end of the path.
        let red: SIMD3<Float> = [0.75, 0.1, 0.05]
        for x in [-4.5, 4.5] as [Float] {
            scene.add(.cylinder, at: [x, 0, -22], size: [1, 9, 1], color: red)
        }
        scene.add(.box, at: [0, 9.3, -22], size: [13.5, 0.9, 1.3], color: red)
        scene.add(.box, at: [0, 7.4, -22], size: [10.5, 0.6, 0.8], color: red)
        scene.lights.append(PointLight(at: [0, 5, -18], color: [1.0, 0.55, 0.4], reach: 6))
        return scene
    }
}
