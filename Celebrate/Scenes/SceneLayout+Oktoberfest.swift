import simd

extension SceneLayout {
    /// A beer tent, long benches, pretzels, and a big wheel.
    static func oktoberfest() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.01, 0.016, 0.07], skyHorizon: [0.22, 0.18, 0.34],
            ambient: [0.33, 0.3, 0.34]
        ), seed: 34)
        scene.ground([0.1, 0.13, 0.07])
        let blue: SIMD3<Float> = [0.1, 0.3, 0.75]
        let white: SIMD3<Float> = [0.88, 0.88, 0.9]
        // The tent: striped walls and a striped peaked roof.
        for index in 0..<14 {
            let x = -26 + Float(index) * 2
            let color = index % 2 == 0 ? blue : white
            let peak: Float = index % 2 == 0 ? 3.5 : 4.1
            scene.add(.box, at: [x, 2.5, -18], size: [2, 5, 0.3], color: color)
            scene.add(.cone, at: [x, 5, -18], size: [2.6, peak, 2.6], color: color)
        }
        scene.add(.box, at: [-13, 2, -17.7], size: [5, 4, 0.1], color: [1.0, 0.7, 0.3],
                  material: .glow)
        scene.bigWheel = [22, 10.5, -20]
        scene.lights(from: [-30, 8, -8], to: [0, 9, -8], colors: [blue, white], count: 30)
        scene.lights(from: [0, 9, -8], to: [30, 8, -8], colors: [blue, white], count: 30)
        for x in [-30, 0, 30] as [Float] { scene.post(at: [x, 0, -8], height: 9) }
        let coats: [SIMD3<Float>] = [[0.15, 0.4, 0.18], [0.7, 0.08, 0.1], [0.85, 0.82, 0.75],
                                     [0.15, 0.2, 0.5]]
        let wood: SIMD3<Float> = [0.4, 0.25, 0.12]
        for (row, z) in ([2, 10] as [Float]).enumerated() {
            for x in [-12, 12] as [Float] {
                scene.add(.box, at: [x, 1.5, z], size: [11, 0.3, 2.2], color: wood)
                for leg in [-4.8, 4.8] as [Float] {
                    scene.add(.box, at: [x + leg, 0.7, z], size: [0.4, 1.4, 1.8], color: wood * 0.7)
                }
                for seat in 0..<4 {
                    scene.dancers.append(Dancer(
                        center: [x - 4 + Float(seat) * 2.7, 0, z - 2], turn: -.pi / 2,
                        coat: coats[(seat + row) % coats.count], hat: [0.12, 0.25, 0.12],
                        holding: .stein
                    ))
                }
            }
        }
        scene.dancers += Dancer.ring(6, around: [0, 0, 4], radius: 4, speed: 0.6, coats: coats,
                                     hat: [0.3, 0.18, 0.08], holding: .stein)
        // A stall hung with pretzels.
        for x in [-26, -20] as [Float] { scene.post(at: [x, 0, 6], height: 6) }
        scene.add(.box, at: [-23, 6, 6], size: [7, 0.3, 1.5], color: blue)
        for x in [-24.5, -23, -21.5] as [Float] {
            scene.pretzel(at: [x, 4.6, 6.4])
        }
        scene.lantern(at: [-23, 7, 6], color: [1.0, 0.75, 0.35])
        scene.lights.append(PointLight(at: [0, 7, 8], color: [1.0, 0.75, 0.45], reach: 10))
        return scene
    }

    /// A knot of baked dough, drawn as a string of beads.
    private mutating func pretzel(at center: SIMD3<Float>) {
        for step in 0..<40 {
            let t = Float(step) / 40 * 2 * .pi
            let x = sin(t) * 0.55 + sin(2 * t) * 0.2
            let y = cos(t) * 0.5 - cos(2 * t) * 0.28
            add(.sphere, at: center + [x, y, 0], size: [0.2, 0.2, 0.2], color: [0.55, 0.26, 0.05])
        }
    }
}
