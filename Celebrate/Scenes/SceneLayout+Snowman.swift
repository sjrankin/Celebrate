import simd

extension SceneLayout {
    /// Three balls of snow with a hat, a carrot, and coal eyes.
    mutating func snowman(at base: SIMD3<Float>, size: Float, hasStickArms: Bool = false) {
        func part(
            _ mesh: MeshKind, _ offset: SIMD3<Float>, _ extent: SIMD3<Float>,
            _ color: SIMD3<Float>, turn: Float = 0, lean: Float = 0
        ) {
            add(mesh, at: base + offset * size, size: extent * size, color: color,
                turn: turn, lean: lean)
        }
        let snow: SIMD3<Float> = [0.85, 0.88, 0.95]
        part(.sphere, [0, 1.4, 0], [3, 2.8, 3], snow)
        part(.sphere, [0, 3.6, 0], [2.1, 2.1, 2.1], snow)
        part(.sphere, [0, 5.2, 0], [1.4, 1.4, 1.4], snow)
        part(.cylinder, [0, 5.75, 0], [1, 1, 1], [0.03, 0.03, 0.04])
        part(.cone, [0, 5.2, 0.65], [0.3, 0.9, 0.3], [1, 0.4, 0.05],
             turn: -.pi / 2, lean: -.pi / 2)
        if hasStickArms {
            let wood: SIMD3<Float> = [0.2, 0.1, 0.035]
            for side in [-1, 1] as [Float] {
                // The arm reaches up and out, ending in two twigs and its own tip.
                part(.cylinder, [side * 0.8, 3.7, 0], [0.2, 2.4, 0.2], wood, lean: -side * 1.1)
                for (along, lean) in [(1.7, 0.35), (1.9, 1.75)] as [(Float, Float)] {
                    part(.cylinder, [side * (0.8 + along * 0.89), 3.7 + along * 0.45, 0],
                         [0.11, 0.8, 0.11], wood, lean: -side * lean)
                }
            }
        }
        for x in [-0.25, 0.25] as [Float] {
            part(.sphere, [x, 5.45, 0.65], [0.18, 0.18, 0.18], [0.02, 0.02, 0.02])
        }
    }
}
