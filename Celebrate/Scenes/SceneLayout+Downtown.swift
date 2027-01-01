import simd

extension SceneLayout {
    /// A wide avenue running between office towers.
    static func downtown() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.012, 0.01, 0.045], skyHorizon: [0.3, 0.17, 0.2],
            moonDirection: [-0.55, 0.42, -0.72], ambient: [0.2, 0.2, 0.3]
        ), seed: 12)
        scene.ground([0.05, 0.05, 0.065])
        for side in [-1, 1] as [Float] {
            for (index, z) in ([-34, -20, -6, 8] as [Float]).enumerated() {
                let height = 17 - Float(index) * 3 + scene.random.float(-2...2)
                scene.tower(at: [side * (20 + Float(index) * 1.5), 0, z], height: height, width: 8)
                scene.tower(at: [side * (33 + Float(index) * 2), 0, z - 4],
                            height: height * 1.3, width: 9)
            }
        }
        for x in [-10, 0, 10] as [Float] {
            scene.tower(at: [x, 0, -52], height: scene.random.float(11...16), width: 8)
        }
        // Lane markings.
        for index in 0..<24 {
            let z = 30 - Float(index) * 3
            for x in [-4.5, 4.5] as [Float] {
                scene.add(.box, at: [x, 0.03, z], size: [0.3, 0.06, 1.6], color: [0.8, 0.78, 0.6])
            }
            scene.add(.box, at: [0, 0.03, z], size: [0.3, 0.06, 3], color: [0.85, 0.6, 0.1])
        }
        for z in [-22, -6, 10] as [Float] {
            for x in [-12, 12] as [Float] {
                scene.add(.cylinder, at: [x, 0, z], size: [0.35, 5, 0.35], color: [0.1, 0.1, 0.12])
                scene.add(.sphere, at: [x, 5.2, z], size: [0.9, 0.9, 0.9], color: [0.9, 0.9, 1.0],
                          material: .glow)
                scene.lights.append(PointLight(at: [x, 5.2, z], color: [0.6, 0.65, 0.8], reach: 6))
            }
        }
        return scene
    }

    /// An office block with some of its windows lit.
    private mutating func tower(at base: SIMD3<Float>, height: Float, width: Float) {
        add(.box, at: base + [0, height / 2, 0], size: [width, height, width],
            color: [0.09, 0.11, 0.18])
        add(.box, at: base + [0, height + 0.3, 0], size: [width * 0.7, 0.6, width * 0.7],
            color: [0.16, 0.17, 0.24])
        for floor in 1..<Int(height / 1.6) {
            for column in -2...2 where random.float(0...1) < 0.35 {
                let color: SIMD3<Float> = random.float(0...1) < 0.55
                    ? [0.85, 0.65, 0.3] : [0.35, 0.6, 0.85]
                add(.box, at: base + [Float(column) * width * 0.18, Float(floor) * 1.6,
                                      width / 2],
                    size: [width * 0.11, 0.8, 0.08], color: color, material: .glow)
            }
        }
    }
}
