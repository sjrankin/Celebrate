import simd

extension SceneLayout {
    /// Big red hearts floating over a pink-lit promenade.
    static func valentine() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.04, 0.006, 0.05], skyHorizon: [0.45, 0.1, 0.24],
            moonDirection: [-0.5, 0.36, -0.79], moonColor: [1.0, 0.8, 0.85],
            ambient: [0.34, 0.2, 0.28]
        ), seed: 17)
        scene.ground([0.11, 0.07, 0.09])
        let red: SIMD3<Float> = [0.85, 0.02, 0.1]
        let pink: SIMD3<Float> = [1.0, 0.35, 0.55]

        scene.heart(at: [0, 7, -12], width: 11, color: red)
        for (index, x) in ([-31, -23, -15, 15, 23, 31] as [Float]).enumerated() {
            let y = scene.random.float(6...10)
            let z = scene.random.float(-12 ... -4)
            scene.heart(at: [x, y, z], width: 4, color: index.isMultiple(of: 2) ? red : pink)
            scene.add(.cylinder, at: [x, 0, z], size: [0.07, y - 2.4, 0.07], color: [0.7, 0.6, 0.6])
        }
        for x in [-27, -14, 14, 27] as [Float] {
            scene.post(at: [x, 0, 6], height: 4)
            scene.lantern(at: [x, 5, 6], color: [1.0, 0.4, 0.55])
        }
        // Boxes of chocolates and bouquets along the path.
        for x in [-10, -6.5, 6.5, 10] as [Float] {
            scene.heart(at: [x, 1.2, 5], width: 2.2, color: red)
        }
        for _ in 0..<130 {
            let x = scene.random.float(-40...40)
            let z = scene.random.float(-22...14)
            if abs(x) < 5 { continue }
            scene.add(.cylinder, at: [x, 0, z], size: [0.1, 1, 0.1], color: [0.05, 0.22, 0.08])
            scene.add(.sphere, at: [x, 1.1, z], size: [0.6, 0.55, 0.6],
                      color: scene.random.float(0...1) < 0.6 ? red : pink)
        }
        scene.add(.box, at: [0, 0.04, 6], size: [7, 0.08, 40], color: [0.3, 0.16, 0.2])
        scene.lights.append(PointLight(at: [0, 9, -5], color: [1.0, 0.3, 0.45], reach: 8))
        return scene
    }

    /// A solid heart made of two balls above a downward cone.
    private mutating func heart(at center: SIMD3<Float>, width: Float, color: SIMD3<Float>) {
        let lobe = width * 0.56
        for side in [-1, 1] as [Float] {
            add(.sphere, at: center + [side * width * 0.22, width * 0.14, 0],
                size: [lobe, lobe, lobe * 0.6], color: color)
        }
        // The cone's point is turned downward, from just under the two balls.
        add(.cone, at: center + [0, width * 0.04, 0], size: [width * 0.96, width * 0.55, width * 0.5],
            color: color, lean: .pi)
    }
}
