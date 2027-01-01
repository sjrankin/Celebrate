import simd

extension SceneLayout {
    /// A ring of standing stones in the snow, round a great fire.
    static func winterSolstice() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.006, 0.014, 0.06], skyHorizon: [0.16, 0.14, 0.3],
            ambient: [0.22, 0.25, 0.4]
        ), seed: 39)
        scene.ground([0.38, 0.43, 0.6])
        let stone: SIMD3<Float> = [0.25, 0.26, 0.3]
        for index in 0..<14 {
            let angle = Float(index) / 14 * 2 * .pi
            // A gap toward the viewer, to see in by.
            if sin(angle) > 0.8 { continue }
            let spot = SIMD3<Float>(cos(angle) * 15, 0, -6 + sin(angle) * 12)
            scene.add(.rounded, at: spot + [0, 3.5, 0], size: [2.2, 7, 1.6], color: stone,
                      turn: .pi / 2 - angle)
            scene.add(.sphere, at: spot + [0, 7, 0], size: [2.2, 0.8, 1.6],
                      color: [0.85, 0.88, 0.96], turn: .pi / 2 - angle)
            if index % 2 == 1 && sin(angle) < 0 {
                let next = Float(index + 1) / 14 * 2 * .pi
                let other = SIMD3<Float>(cos(next) * 15, 7.6, -6 + sin(next) * 12)
                scene.strut(from: spot + [0, 7.6, 0], to: other, width: 1.1, color: stone * 1.2)
            }
        }
        for turn in [0.2, 1.25, 2.3] as [Float] {
            scene.add(.cylinder, at: [0, 0.4, -6], size: [0.6, 5, 0.6], color: [0.18, 0.09, 0.04],
                      turn: turn, lean: 0.55)
        }
        scene.add(.cone, at: [0, 0.3, -6], size: [4, 6.5, 4], color: [1.0, 0.32, 0.02],
                  material: .twinkle)
        scene.add(.cone, at: [0, 0.3, -5.6], size: [2.2, 4, 2.2], color: [1.0, 0.7, 0.1],
                  material: .glow)
        scene.lights.append(PointLight(at: [0, 4, -4], color: [1.6, 0.7, 0.15], reach: 11))
        for _ in 0..<44 {
            let x = scene.random.float(-55...55)
            let z = scene.random.float(-45 ... -24)
            scene.pine(at: [x, 0, z], height: scene.random.float(5...10), snow: true)
        }
        let cloaks: [SIMD3<Float>] = [[0.45, 0.05, 0.08], [0.06, 0.28, 0.14], [0.7, 0.7, 0.76],
                                      [0.2, 0.1, 0.35]]
        scene.dancers += Dancer.ring(9, around: [0, 0, -6], radius: 7, speed: 0.22,
                                     coats: cloaks)
        return scene
    }
}
