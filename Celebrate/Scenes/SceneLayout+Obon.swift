import simd

extension SceneLayout {
    /// Bon dancers circling a drum tower, with lanterns strung above.
    static func obon() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.008, 0.012, 0.055], skyHorizon: [0.14, 0.14, 0.3],
            ambient: [0.3, 0.27, 0.34]
        ), seed: 37)
        scene.ground([0.1, 0.09, 0.07])
        let wood: SIMD3<Float> = [0.4, 0.2, 0.08]
        let red: SIMD3<Float> = [0.75, 0.05, 0.04]
        let white: SIMD3<Float> = [0.9, 0.88, 0.84]
        // The tower, with its great drum.
        for x in [-2.5, 2.5] as [Float] {
            for z in [-10.5, -5.5] as [Float] {
                scene.add(.cylinder, at: [x, 0, z], size: [0.45, 9, 0.45], color: wood)
            }
        }
        scene.add(.box, at: [0, 4, -8], size: [6, 0.4, 6], color: wood)
        for index in 0..<8 {
            scene.add(.box, at: [-2.6 + Float(index) * 0.75, 3, -4.9], size: [0.75, 2, 0.15],
                      color: index % 2 == 0 ? red : white)
        }
        scene.add(.cylinder, at: [0, 7.2, -9], size: [2.8, 1.4, 2.8], color: red,
                  turn: -.pi / 2, lean: .pi / 2)
        scene.add(.sphere, at: [0, 7.2, -7.6], size: [2.6, 2.6, 0.3], color: white)
        scene.add(.cone, at: [0, 9, -8], size: [9, 2.6, 9], color: [0.09, 0.09, 0.13])
        // Lines of lanterns out to posts all round.
        for (x, z) in [(-22, -2), (22, -2), (-18, -18), (18, -18)] as [(Float, Float)] {
            scene.post(at: [x, 0, z], height: 6)
            for index in 1..<9 {
                let t = Float(index) / 9
                let spot = SIMD3<Float>(x * t, 8.6 - 2.6 * t - sin(t * .pi), -8 + (z + 8) * t)
                scene.lantern(at: spot, color: index % 2 == 0 ? [1, 0.2, 0.12] : [1, 0.85, 0.6],
                              lit: index == 5)
            }
        }
        let yukata: [SIMD3<Float>] = [[0.1, 0.2, 0.55], white, [0.6, 0.08, 0.25], [0.1, 0.4, 0.4],
                                      [0.4, 0.2, 0.55]]
        scene.dancers += Dancer.ring(18, around: [0, 0, -6], radius: 10, speed: 0.18,
                                     coats: yukata)
        scene.dancers.append(Dancer(center: [0, 4.2, -6.5], coat: [0.1, 0.15, 0.4], hat: white))
        for x in [-34, -28, 28, 34] as [Float] {
            scene.leafyTree(at: [x, 0, -14], height: scene.random.float(7...9),
                            colors: [[0.05, 0.16, 0.08]])
        }
        scene.lights.append(PointLight(at: [0, 8, 2], color: [1.0, 0.65, 0.35], reach: 10))
        return scene
    }
}
