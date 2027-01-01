import simd

extension SceneLayout {
    /// A Seder table in an olive garden, before old stone houses.
    static func passover() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.008, 0.012, 0.06], skyHorizon: [0.24, 0.15, 0.22],
            ambient: [0.34, 0.28, 0.3]
        ), seed: 33)
        scene.ground([0.13, 0.11, 0.07])
        let stone: SIMD3<Float> = [0.6, 0.5, 0.35]
        for (index, x) in ([-34, -24, 24, 34] as [Float]).enumerated() {
            let height = 6 + Float(index % 2) * 3
            scene.add(.box, at: [x, height / 2, -22], size: [9, height, 6], color: stone)
            scene.add(.sphere, at: [x, height, -22], size: [6, 3.5, 5], color: stone * 1.15)
            for offset in [-2, 2] as [Float] {
                scene.add(.box, at: [x + offset, height * 0.55, -18.9], size: [1.2, 2, 0.1],
                          color: [1.0, 0.72, 0.3], material: .glow)
            }
        }
        let olive: [SIMD3<Float>] = [[0.16, 0.22, 0.12], [0.24, 0.3, 0.17]]
        for x in [-27, -19, -13, 13, 19, 27] as [Float] {
            scene.leafyTree(at: [x, 0, -9], height: scene.random.float(5...7), colors: olive)
        }
        // The table, laid with candlesticks, matzah, wine, and the Seder plate.
        scene.add(.box, at: [0, 1.7, 2], size: [20, 0.35, 5], color: [0.92, 0.91, 0.86])
        for x in [-9, 9] as [Float] {
            for z in [0.2, 3.8] as [Float] {
                scene.add(.cylinder, at: [x, 0, z], size: [0.4, 1.6, 0.4],
                    color: [0.25, 0.14, 0.07])
            }
        }
        for x in [-3, 3] as [Float] {
            scene.add(.cylinder, at: [x, 1.85, 2], size: [0.3, 1.5, 0.3], color: [0.75, 0.75, 0.8])
            scene.add(.cylinder, at: [x, 3.3, 2], size: [0.18, 0.8, 0.18],
                color: [0.95, 0.94, 0.88])
            scene.add(.cone, at: [x, 4.1, 2], size: [0.28, 0.55, 0.28], color: [1.0, 0.7, 0.2],
                      material: .twinkle)
        }
        scene.add(.cylinder, at: [0, 1.88, 2.4], size: [2.6, 0.12, 2.6], color: [0.2, 0.35, 0.7])
        let foods: [SIMD3<Float>] = [[0.9, 0.88, 0.8], [0.35, 0.2, 0.1], [0.2, 0.45, 0.1],
                                     [0.7, 0.4, 0.2], [0.5, 0.05, 0.1], [0.3, 0.55, 0.15]]
        for (index, color) in foods.enumerated() {
            let angle = Float(index) / Float(foods.count) * 2 * .pi
            scene.add(.sphere, at: [cos(angle) * 0.8, 2.1, 2.4 + sin(angle) * 0.8],
                      size: [0.5, 0.35, 0.5], color: color)
        }
        for layer in 0..<3 {
            scene.add(.box, at: [6, 1.95 + Float(layer) * 0.16, 2], size: [1.8, 0.1, 1.8],
                      color: [0.85, 0.68, 0.4], turn: Float(layer) * 0.15)
        }
        for x in [-7.5, -5.5, -1.8, 1.8, 4.4, 8] as [Float] {
            scene.add(.cylinder, at: [x, 1.85, 3.4], size: [0.15, 0.4, 0.15],
                color: [0.7, 0.7, 0.75])
            scene.add(.sphere, at: [x, 2.45, 3.4], size: [0.55, 0.5, 0.55],
                color: [0.45, 0.02, 0.08])
        }
        scene.lights.append(PointLight(at: [0, 5, 4], color: [1.2, 0.85, 0.45], reach: 7))
        let coats: [SIMD3<Float>] = [[0.1, 0.18, 0.45], [0.8, 0.8, 0.82], [0.35, 0.1, 0.3],
                                     [0.1, 0.35, 0.3]]
        for (index, x) in ([-8, -4.5, -1.2, 2.2, 5.5, 8.5] as [Float]).enumerated() {
            scene.picnickers.append(Picnicker(
                position: [x, 0.9, -1.2], turn: -.pi / 2, coat: coats[index % coats.count],
                activity: index % 2 == 0 ? .drinking : .gazing
            ))
        }
        for x in [-11.5, 11.5] as [Float] {
            scene.picnickers.append(Picnicker(
                position: [x, 0.9, 2], turn: x < 0 ? 0 : .pi, coat: coats[x < 0 ? 2 : 3],
                activity: .eating
            ))
        }
        return scene
    }
}
