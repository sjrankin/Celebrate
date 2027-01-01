import simd

extension SceneLayout {
    /// Paper lanterns afloat off a palm-lined shore.
    static func summer() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.004, 0.02, 0.07], skyHorizon: [0.3, 0.13, 0.09],
            moonDirection: [0.4, 0.3, -0.85], moonColor: [1.0, 0.8, 0.55],
            ambient: [0.2, 0.2, 0.3]
        ), seed: 4)
        scene.ground([0.0, 0.05, 0.09], material: .water)
        let colors: [SIMD3<Float>] = [[1.0, 0.4, 0.12], [1.0, 0.7, 0.2], [0.95, 0.2, 0.15]]
        for index in 0..<36 {
            let x = scene.random.float(-36...36)
            let z = scene.random.float(-30...14)
            scene.lantern(at: [x, 0.8, z], color: colors[index % colors.count], lit: index < 8)
        }
        for side in [-1, 1] as [Float] {
            scene.add(.sphere, at: [side * 33, -0.5, -10], size: [28, 4, 22],
                      color: [0.3, 0.22, 0.12])
            for _ in 0..<4 {
                let x = side * scene.random.float(22...42)
                let z = scene.random.float(-16 ... -4)
                let height = scene.random.float(9...13)
                scene.add(.cylinder, at: [x, 0, z], size: [0.7, height, 0.7],
                          color: [0.23, 0.15, 0.08])
                for leaf in 0..<7 {
                    let angle = Float(leaf) / 7 * 2 * .pi
                    scene.add(.sphere,
                              at: [x + cos(angle) * 2.2, height - 0.7, z - sin(angle) * 2.2],
                              size: [5.2, 0.5, 1.4], color: [0.06, 0.25, 0.1], turn: angle,
                              lean: -0.42)
                }
            }
        }
        // A jetty reaching out from the shore.
        for index in 0..<12 {
            scene.add(.box, at: [0, 0.7, 8 + Float(index) * 2], size: [5, 0.3, 1.8],
                      color: [0.2, 0.12, 0.07])
        }
        return scene
    }
}
