import simd

extension SceneLayout {
    /// An evening ceremony: a flowered arch, an aisle, chairs, and strings of lights.
    static func wedding() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.015, 0.018, 0.075], skyHorizon: [0.38, 0.22, 0.22],
            moonColor: [1.0, 0.92, 0.82], ambient: [0.32, 0.28, 0.32]
        ), seed: 16)
        scene.ground([0.09, 0.15, 0.08])
        let flowers: [SIMD3<Float>] = [[0.95, 0.95, 0.92], [0.98, 0.72, 0.76], [0.95, 0.9, 0.7]]
        let white: SIMD3<Float> = [0.8, 0.8, 0.78]

        // The arch.
        for index in 0..<150 {
            let t = Float(index) / 149 * .pi
            let spot = SIMD3<Float>(cos(t) * 6, sin(t) * 6 + 4, -8)
            let jitter = scene.random.direction() * 0.5
            scene.add(.sphere, at: spot + jitter, size: [0.9, 0.9, 0.9],
                      color: index.isMultiple(of: 4) ? [0.1, 0.28, 0.12] : flowers[index % 3])
        }
        for x in [-6, 6] as [Float] {
            scene.add(.cylinder, at: [x, 0, -8], size: [0.6, 4.2, 0.6], color: white)
        }
        scene.lights.append(PointLight(at: [0, 6, -4], color: [1.0, 0.82, 0.55], reach: 7))

        // Aisle and chairs.
        scene.add(.box, at: [0, 0.04, 7], size: [5, 0.08, 30], color: [0.75, 0.7, 0.66])
        for row in 0..<6 {
            let z = Float(row) * 3.4 - 1
            for side in [-1, 1] as [Float] {
                for seat in 0..<4 {
                    let x = side * (4.6 + Float(seat) * 2.2)
                    scene.add(.box, at: [x, 1, z], size: [1.5, 0.2, 1.4], color: white)
                    scene.add(.box, at: [x, 1.9, z + 0.65], size: [1.5, 1.6, 0.15], color: white)
                    scene.add(.box, at: [x, 0.5, z], size: [1.2, 1, 0.12], color: white)
                }
                scene.add(.sphere, at: [side * 3.1, 1.3, z], size: [0.9, 0.9, 0.9],
                          color: flowers[row % 3])
            }
        }
        // Strings of warm bulbs.
        let warm: [SIMD3<Float>] = [[1.0, 0.75, 0.38]]
        for side in [-1, 1] as [Float] {
            for z in [-12, 4, 18] as [Float] { scene.post(at: [side * 16, 0, z], height: 9) }
            scene.lights(from: [side * 16, 9, -12], to: [side * 16, 9, 4], colors: warm)
            scene.lights(from: [side * 16, 9, 4], to: [side * 16, 9, 18], colors: warm)
            scene.lights.append(PointLight(at: [side * 14, 7, 2], color: [1.0, 0.7, 0.35], reach: 6))
        }
        scene.lights(from: [-16, 9, -12], to: [16, 9, -12], colors: warm, count: 34)

        for index in -6...6 where abs(index) > 1 {
            scene.leafyTree(at: [Float(index) * 7.5, 0, scene.random.float(-32 ... -22)],
                            height: scene.random.float(7...11),
                            colors: [[0.05, 0.18, 0.09], [0.08, 0.23, 0.11]])
        }
        return scene
    }
}
