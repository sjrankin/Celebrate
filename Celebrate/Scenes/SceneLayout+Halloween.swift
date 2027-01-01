import simd

extension SceneLayout {
    /// Jack-o'-lanterns, graves, bare trees, and a house on a hill.
    static func halloween() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.015, 0.0, 0.035], skyHorizon: [0.09, 0.16, 0.08],
            moonDirection: [-0.3, 0.33, -0.89], moonColor: [0.9, 1.0, 0.6],
            ambient: [0.14, 0.16, 0.2]
        ), seed: 6)
        scene.ground([0.05, 0.08, 0.05])
        scene.add(.sphere, at: [0, -3, -24], size: [44, 16, 26], color: [0.05, 0.07, 0.06])
        scene.house(at: [0, 4.5, -22], size: [9, 9, 6], walls: [0.08, 0.06, 0.11],
                    roof: [0.05, 0.03, 0.07], window: [0.8, 0.9, 0.2])
        scene.add(.box, at: [6, 12, -22], size: [3, 15, 3], color: [0.08, 0.06, 0.11])
        scene.add(.cone, at: [6, 19.5, -22], size: [5, 5, 5], color: [0.05, 0.03, 0.07])

        let bark: SIMD3<Float> = [0.09, 0.07, 0.06]
        for x in [-36, -23, 21, 34] as [Float] {
            let z = scene.random.float(-18 ... -4)
            let height = scene.random.float(8...12)
            scene.add(.cylinder, at: [x, 0, z], size: [1, height, 1], color: bark)
            for branch in 0..<6 {
                let side: Float = branch.isMultiple(of: 2) ? 1 : -1
                let y = height * (0.45 + Float(branch) * 0.09)
                scene.add(.cylinder, at: [x, y, z], size: [0.3, scene.random.float(3...5), 0.3],
                          color: bark, lean: side * scene.random.float(0.6...1.2))
            }
        }
        for index in 0..<14 {
            let x = Float(index % 7) * 4.5 - 30 + (index < 7 ? 0 : 33)
            let z = scene.random.float(-6...0)
            scene.add(.box, at: [x, 1.1, z], size: [1.6, 2.2, 0.4], color: [0.25, 0.27, 0.3],
                      lean: scene.random.float(-0.15...0.15))
        }
        for index in 0..<13 {
            let x = Float(index - 6) * 4 + scene.random.float(-1...1)
            let z = scene.random.float(4...11)
            let size = scene.random.float(1.4...2.4)
            scene.add(.sphere, at: [x, size * 0.42, z], size: [size, size * 0.85, size],
                      color: [0.85, 0.3, 0.0])
            scene.add(.cylinder, at: [x, size * 0.8, z], size: [0.22, 0.45, 0.22],
                      color: [0.15, 0.22, 0.05])
            let face: SIMD3<Float> = [1.0, 0.8, 0.2]
            for eye in [-0.18, 0.18] as [Float] {
                scene.add(.cone, at: [x + eye * size, size * 0.46, z + size * 0.48],
                          size: [size * 0.2, size * 0.18, 0.12], color: face, material: .glow)
            }
            scene.add(.box, at: [x, size * 0.26, z + size * 0.47],
                      size: [size * 0.5, size * 0.1, 0.12], color: face, material: .glow)
            if index.isMultiple(of: 2) {
                scene.lights.append(PointLight(
                    at: [x, size * 0.6, z + size], color: [1.0, 0.45, 0.05], reach: 2.5
                ))
            }
        }
        for spot in [[-22, 14], [-8, 16], [9, 15], [23, 13]] as [SIMD2<Float>] {
            scene.animals.append(Animal(species: .cat, home: [spot.x, 0, spot.y], size: 1.2))
        }
        return scene
    }
}
