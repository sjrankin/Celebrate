import simd

extension SceneLayout {
    /// A great kinara of seven candles on a woven mat, with the harvest.
    static func kwanzaa() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.012, 0.01, 0.05], skyHorizon: [0.24, 0.12, 0.08],
            ambient: [0.3, 0.24, 0.24]
        ), seed: 35)
        scene.ground([0.12, 0.08, 0.05])
        let red: SIMD3<Float> = [0.8, 0.03, 0.03]
        let green: SIMD3<Float> = [0.03, 0.45, 0.12]
        let black: SIMD3<Float> = [0.02, 0.02, 0.02]
        let wood: SIMD3<Float> = [0.35, 0.18, 0.07]
        // The mat, banded.
        for index in 0..<16 {
            scene.add(.box, at: [0, 0.06, -8.5 + Float(index) * 0.8], size: [24, 0.12, 0.8],
                      color: index % 2 == 0 ? [0.65, 0.48, 0.2] : [0.45, 0.28, 0.1])
        }
        // The kinara.
        scene.add(.box, at: [0, 0.8, -6], size: [13, 1.2, 2], color: wood)
        scene.add(.box, at: [0, 1.8, -6], size: [8, 0.9, 1.6], color: wood * 1.2)
        for index in 0..<7 {
            let x = -5.4 + Float(index) * 1.8
            let y = 2.3 + Float(3 - abs(index - 3)) * 0.55
            let color = index < 3 ? red : index == 3 ? black : green
            scene.add(.cylinder, at: [x, 1.4, -6], size: [0.9, y - 1.4, 0.9], color: wood)
            scene.add(.cylinder, at: [x, y, -6], size: [0.55, 3.4, 0.55], color: color)
            scene.add(.cone, at: [x, y + 3.4, -6], size: [0.6, 1.2, 0.6], color: [1.0, 0.65, 0.1],
                      material: .twinkle)
        }
        scene.lights.append(PointLight(at: [0, 8, -3], color: [1.4, 0.85, 0.35], reach: 9))
        // Ears of corn, a bowl of fruit, and the unity cup.
        for x in [-10, -9, -8] as [Float] {
            scene.add(.sphere, at: [x, 0.5, 0], size: [0.8, 0.8, 2.6], color: [0.95, 0.72, 0.1],
                      turn: x * 0.4)
            scene.add(.sphere, at: [x, 0.45, -1.2], size: [0.9, 0.5, 1.2], color: [0.3, 0.45, 0.1])
        }
        scene.add(.sphere, at: [8.5, 0.6, 0], size: [4, 1.2, 3], color: wood)
        let fruit: [SIMD3<Float>] = [red, [1.0, 0.45, 0.02], [0.95, 0.8, 0.1], green, red]
        for (index, color) in fruit.enumerated() {
            scene.add(.sphere, at: [7.2 + Float(index) * 0.65, 1.4, Float(index % 2) * 0.6 - 0.3],
                      size: [1, 1, 1], color: color)
        }
        scene.add(.cylinder, at: [0, 0.1, 1], size: [0.5, 1.2, 0.5], color: wood)
        scene.add(.cylinder, at: [0, 1.2, 1], size: [1.5, 1.4, 1.5], color: wood * 1.4)
        let cloth: [SIMD3<Float>] = [red, green, [0.95, 0.65, 0.05], [0.4, 0.1, 0.5]]
        scene.dancers += Dancer.ring(7, around: [-19, 0, 2], radius: 5.5, speed: 0.45,
                                     coats: cloth)
        scene.dancers += Dancer.ring(7, around: [19, 0, 2], radius: 5.5, speed: -0.45,
                                     coats: cloth)
        // Drums.
        for x in [-13, -11.5, 12, 13.5] as [Float] {
            scene.add(.cylinder, at: [x, 0, 8], size: [1.2, 2, 1.2], color: wood)
            scene.add(.cylinder, at: [x, 2, 8], size: [1.3, 0.2, 1.3], color: [0.85, 0.75, 0.55])
        }
        for x in [-28, -14, 14, 28] as [Float] {
            scene.post(at: [x, 0, -12], height: 6)
            scene.lantern(at: [x, 7, -12], color: x < 0 ? [1, 0.25, 0.15] : [0.25, 1, 0.35])
        }
        return scene
    }
}
