import simd

extension SceneLayout {
    /// A gateway, red lanterns, firecrackers, and a dancing dragon.
    static func chineseNewYear() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.012, 0.006, 0.04], skyHorizon: [0.3, 0.07, 0.07],
            ambient: [0.3, 0.2, 0.22]
        ), seed: 31)
        scene.ground([0.09, 0.05, 0.05])
        let red: SIMD3<Float> = [0.75, 0.03, 0.02]
        let gold: SIMD3<Float> = [0.95, 0.65, 0.08]
        // The gateway.
        for x in [-9, -4, 4, 9] as [Float] {
            scene.add(.cylinder, at: [x, 0, -18], size: [1, 9, 1], color: red)
        }
        for (width, y) in [(22, 9), (11, 11.4)] as [(Float, Float)] {
            scene.add(.box, at: [0, y, -18], size: [width, 1, 1.4], color: red)
            scene.add(.box, at: [0, y + 0.75, -18], size: [width + 2, 0.5, 2.4],
                      color: [0.05, 0.35, 0.22])
            for x in [-1, 1] as [Float] {
                scene.add(.cone, at: [x * (width / 2 + 0.8), y + 0.8, -18], size: [0.8, 1.6, 0.8],
                          color: gold, lean: -x * 0.5)
            }
        }
        scene.add(.box, at: [0, 10.2, -17.2], size: [4.5, 1.2, 0.2], color: gold, material: .glow)
        // Shops on either side.
        for x in [-34, -23, 23, 34] as [Float] {
            scene.house(at: [x, 0, -16], size: [9, 6, 6], walls: [0.4, 0.05, 0.04],
                        roof: [0.06, 0.25, 0.18], window: [1.0, 0.7, 0.25])
        }
        for z in [-6, 10] as [Float] {
            for x in [-20, 20] as [Float] { scene.post(at: [x, 0, z], height: 8) }
            for index in 0...12 {
                let t = Float(index) / 12
                scene.lantern(at: [-20 + 40 * t, 8 - sin(t * .pi) * 0.8, z], color: [1, 0.12, 0.06],
                              lit: z < 0 && index % 4 == 2)
            }
        }
        // Strings of firecrackers.
        for x in [-15, 15] as [Float] {
            scene.post(at: [x, 0, 2], height: 7)
            for index in 0..<18 {
                let y = 6.6 - Float(index) * 0.32
                for side in [-0.25, 0.25] as [Float] {
                    scene.add(.cylinder, at: [x + side, y, 2.4], size: [0.18, 0.55, 0.18],
                              color: red, lean: side * 3)
                }
            }
        }
        scene.dragon = [0, 0, 0]
        let silks: [SIMD3<Float>] = [red, gold, [0.1, 0.2, 0.6], [0.1, 0.45, 0.25]]
        for index in 0..<14 {
            let side: Float = index < 7 ? -1 : 1
            scene.dancers.append(Dancer(
                center: [side * (19 + Float(index % 7) * 2.4), 0, 6 + Float(index % 3) * 3],
                turn: side < 0 ? -0.5 : -2.6, coat: silks[index % silks.count]
            ))
        }
        return scene
    }
}
