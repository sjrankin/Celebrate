import simd

extension SceneLayout {
    /// Snow, a decorated tree, a cabin, and a snowman.
    static func winter() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.008, 0.02, 0.06], skyHorizon: [0.1, 0.16, 0.3],
            ambient: [0.2, 0.25, 0.4]
        ), seed: 2)
        scene.ground([0.5, 0.56, 0.7])
        for _ in 0..<70 {
            let x = scene.random.float(-60...60)
            let z = scene.random.float(-45...6)
            // Leave clear views of the big tree and the cabin.
            let hidesTree = abs(x) < 13 && z > -14
            let hidesCabin = abs(x + 19) < 8 && z > -12
            if hidesTree || hidesCabin { continue }
            scene.pine(at: [x, 0, z], height: scene.random.float(4...10), snow: true)
        }

        // The decorated tree.
        scene.pine(at: [0, 0, -6], height: 17, snow: false)
        let ornaments: [SIMD3<Float>] = [
            [1, 0.15, 0.1], [1, 0.8, 0.2], [0.2, 0.6, 1], [0.3, 1, 0.4],
        ]
        for index in 0..<150 {
            let t = Float(index) / 150
            let angle = t * 38
                        let color = ornaments[index % ornaments.count]
            let height = 3.6 + t * 12.4
            // Sit just outside whichever tier of branches is widest at this height.
            let radius = (0..<3).map { tier -> Float in
                let base = 17 * (0.18 + Float(tier) * 0.23)
                let rise = (height - base) / (17 * 0.42)
                let width = 17 * (0.55 - Float(tier) * 0.12)
                return (0...1).contains(rise) ? width / 2 * (1 - rise) : 0
            }.max() ?? 0
            let reach = radius + 0.12
            scene.add(.sphere, at: [cos(angle) * reach, height, -6 + sin(angle) * reach],
                      size: [0.34, 0.34, 0.34], color: color, material: .twinkle)
        }
        scene.add(.sphere, at: [0, 17.2, -6], size: [1.1, 1.1, 1.1], color: [1, 0.85, 0.3],
                  material: .glow)
        scene.lights.append(PointLight(at: [0, 8, 0], color: [1.0, 0.7, 0.35], reach: 7))

        scene.house(at: [-18, 0, -8], size: [8, 4.5, 6], walls: [0.28, 0.14, 0.09],
                    roof: [0.75, 0.8, 0.9], window: [1.0, 0.65, 0.25])

        let snow: SIMD3<Float> = [0.85, 0.88, 0.95]
        scene.add(.sphere, at: [13, 1.4, 2], size: [3, 2.8, 3], color: snow)
        scene.add(.sphere, at: [13, 3.6, 2], size: [2.1, 2.1, 2.1], color: snow)
        scene.add(.sphere, at: [13, 5.2, 2], size: [1.4, 1.4, 1.4], color: snow)
        scene.add(.cylinder, at: [13, 5.75, 2], size: [1, 1, 1], color: [0.03, 0.03, 0.04])
        scene.add(.cone, at: [13, 5.2, 2.65], size: [0.3, 0.9, 0.3], color: [1, 0.4, 0.05],
                  turn: -.pi / 2, lean: -.pi / 2)
        for x in [-0.25, 0.25] as [Float] {
            scene.add(.sphere, at: [13 + x, 5.45, 2.65], size: [0.18, 0.18, 0.18],
                      color: [0.02, 0.02, 0.02])
        }
        scene.lights.append(PointLight(at: [13, 6, 7], color: [0.3, 0.4, 0.7], reach: 5))
        return scene
    }
}
