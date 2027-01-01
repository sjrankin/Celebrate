import simd

extension SceneLayout {
    /// A rose garden with a glowing heart and a candlelit table for two.
    static func anniversary() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.02, 0.008, 0.055], skyHorizon: [0.34, 0.1, 0.18],
            moonDirection: [0.46, 0.34, -0.82], moonColor: [1.0, 0.82, 0.75],
            ambient: [0.28, 0.2, 0.28]
        ), seed: 14)
        scene.ground([0.07, 0.11, 0.07])

        // A heart of lights.
        for index in 0..<72 {
            let t = Float(index) / 72 * 2 * .pi
            let x = 16 * pow(sin(t), 3)
            let y = 13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t)
            scene.add(.sphere, at: [x * 0.45, 8 + y * 0.45, -14], size: [0.55, 0.55, 0.55],
                      color: [1.0, 0.18, 0.3], material: .twinkle)
        }
        scene.lights.append(PointLight(at: [0, 8, -11], color: [1.0, 0.2, 0.35], reach: 7))

        // A smaller metal heart turning inside it.
        scene.spinningHearts = [
            SpinningHeart(center: [0, 7.3, -14], width: 7, color: [0.85, 0.02, 0.1]),
        ]

        // Rose bushes.
        for _ in 0..<60 {
            let x = scene.random.float(-45...45)
            let z = scene.random.float(-26...6)
            if abs(x) < 11 { continue }
            let size = scene.random.float(1.8...3.4)
            scene.add(.sphere, at: [x, size * 0.35, z], size: [size, size * 0.8, size],
                      color: [0.04, 0.17, 0.07])
            for _ in 0..<7 {
                var direction = scene.random.direction()
                direction.y = abs(direction.y)
                direction.z = abs(direction.z)
                scene.add(.sphere,
                          at: [x, size * 0.35, z] + direction * SIMD3(0.5, 0.4, 0.5) * size,
                          size: [0.45, 0.45, 0.45], color: [0.8, 0.04, 0.12])
            }
        }
        // Table for two.
        scene.add(.cylinder, at: [0, 0, 4], size: [0.5, 2.2, 0.5], color: [0.3, 0.3, 0.34])
        scene.add(.cylinder, at: [0, 2.2, 4], size: [4.6, 0.25, 4.6], color: [0.9, 0.88, 0.85])
        for x in [-4, 4] as [Float] {
            scene.add(.box, at: [x, 1.3, 4], size: [1.8, 0.25, 1.8], color: [0.35, 0.2, 0.12])
            scene.add(.box, at: [x * 1.22, 2.6, 4], size: [0.25, 2.6, 1.8], color: [0.35, 0.2, 0.12])
            scene.add(.cylinder, at: [x * 0.2, 2.45, 4], size: [0.22, 1.2, 0.22],
                      color: [0.95, 0.9, 0.8])
            scene.add(.cone, at: [x * 0.2, 3.65, 4], size: [0.32, 0.6, 0.32],
                      color: [1.0, 0.7, 0.2], material: .twinkle)
        }
        scene.lights.append(PointLight(at: [0, 4.5, 5], color: [1.1, 0.65, 0.3], reach: 5))
        for x in [-22, -12, 12, 22] as [Float] {
            scene.post(at: [x, 0, 9], height: 2.2)
            scene.lantern(at: [x, 3, 9], color: [1.0, 0.55, 0.3])
        }
        return scene
    }
}
