import simd

extension SceneLayout {
    /// A snowy shopping street, with people carrying their parcels home.
    static func boxingDay() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.012, 0.022, 0.07], skyHorizon: [0.22, 0.24, 0.38],
            ambient: [0.3, 0.33, 0.45]
        ), seed: 38)
        scene.ground([0.45, 0.5, 0.65])
        let walls: [SIMD3<Float>] = [[0.45, 0.1, 0.08], [0.1, 0.22, 0.35], [0.12, 0.3, 0.18],
                                     [0.4, 0.28, 0.14]]
        for (index, x) in ([-36, -26, -16, 16, 26, 36] as [Float]).enumerated() {
            scene.house(at: [x, 0, -15], size: [8.5, 5.5 + Float(index % 2) * 1.5, 6],
                        walls: walls[index % walls.count], roof: [0.75, 0.8, 0.92],
                        window: [1.0, 0.75, 0.35])
            // Striped awnings.
            for stripe in 0..<6 {
                scene.add(.box, at: [x - 2.75 + Float(stripe) * 1.1, 2, -11.4],
                          size: [1.1, 0.25, 1.4],
                          color: stripe % 2 == 0 ? [0.8, 0.05, 0.08] : [0.9, 0.9, 0.92])
            }
        }
        scene.pine(at: [0, 0, -14], height: 12, snow: true)
        for index in 0..<40 {
            let t = Float(index) / 40
            let radius = 3.3 * (1 - t)
            scene.add(.sphere, at: [cos(t * 30) * radius, 2.4 + t * 8, -14 + sin(t * 30) * radius],
                      size: [0.35, 0.35, 0.35],
                      color: index % 2 == 0 ? [1, 0.25, 0.15] : [1, 0.8, 0.25], material: .twinkle)
        }
        // Stacks of boxes outside.
        for (x, z) in [(-10, -4), (9, -5), (-24, 4), (25, 2)] as [(Float, Float)] {
            var y: Float = 0
            for (index, size) in ([2.4, 1.8, 1.2] as [Float]).enumerated() {
                scene.add(.box, at: [x, y + size / 2, z], size: [size, size, size],
                          color: walls[(index + Int(abs(x))) % walls.count] * 1.6,
                          turn: Float(index) * 0.4)
                y += size
            }
        }
        scene.snowman(at: [-16, 0, 9], size: 0.9, hasStickArms: true)
        let coats: [SIMD3<Float>] = [[0.6, 0.06, 0.08], [0.08, 0.2, 0.5], [0.1, 0.4, 0.22],
                                     [0.45, 0.15, 0.45], [0.7, 0.45, 0.1]]
        scene.dancers += Dancer.ring(6, around: [0, 0, 2], radius: 8, speed: 0.2, coats: coats,
                                     hat: [0.5, 0.05, 0.05], holding: .parcel)
        scene.dancers += Dancer.ring(3, around: [-18, 0, -3], radius: 4, speed: -0.3,
                                     coats: coats.reversed(), holding: .parcel)
        scene.dancers += Dancer.ring(3, around: [18, 0, -3], radius: 4, speed: 0.3,
                                     coats: coats, holding: .parcel)
        for x in [-21, -7, 7, 21] as [Float] {
            scene.post(at: [x, 0, -8], height: 5)
            scene.lantern(at: [x, 6, -8], color: [1.0, 0.75, 0.4])
        }
        return scene
    }
}
