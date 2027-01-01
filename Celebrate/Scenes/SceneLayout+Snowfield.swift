import simd

extension SceneLayout {
    /// Open snow with drifts, a split-rail fence, and a treeline far off.
    static func snowfield() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.01, 0.025, 0.08], skyHorizon: [0.2, 0.26, 0.42],
            moonDirection: [0.35, 0.34, -0.87], ambient: [0.24, 0.3, 0.46]
        ), seed: 11)
        let snow: SIMD3<Float> = [0.55, 0.6, 0.74]
        scene.ground(snow)
        for _ in 0..<45 {
            let x = scene.random.float(-55...55)
            let z = scene.random.float(-35...22)
            let width = scene.random.float(6...18)
            let height = scene.random.float(1.2...2.6)
            scene.add(.sphere, at: [x, -0.4, z], size: [width, height, width * 0.6],
                      color: snow)
            scene.drifts.append(Drift(
                center: [x, -0.4, z], radius: [width / 2, height / 2, width * 0.3]
            ))
        }
        for index in 0..<55 {
            let x = -82 + Float(index) * 3 + scene.random.float(-1...1)
            scene.pine(at: [x, 0, scene.random.float(-62 ... -48)],
                       height: scene.random.float(4...8), snow: true)
        }
        // A fence wandering off into the distance.
        for index in 0..<20 {
            let t = Float(index)
            let x = 10 + sin(t * 0.35) * 5 + t * 0.4
            let z = 22 - t * 2.4
            scene.add(.box, at: [x, 1.2, z], size: [0.35, 2.4, 0.35], color: [0.2, 0.13, 0.09])
            scene.add(.sphere, at: [x, 2.5, z], size: [0.6, 0.35, 0.6], color: [0.85, 0.88, 0.96])
        }
        // A stand of pines for the Yeti to stroll through, with gaps to see it by.
        scene.cryptid = Cryptid(species: .yeti, depth: -27)
        for index in 0..<26 {
            let x = -50 + Float(index) * 4 + scene.random.float(-1...1)
            scene.pine(at: [x, 0, scene.random.float(-40 ... -32)],
                       height: scene.random.float(6...10), snow: true)
            if index % 4 == 1 {
                scene.pine(at: [x, 0, scene.random.float(-22 ... -17)],
                           height: scene.random.float(5...8), snow: true)
            }
        }
        scene.pine(at: [-23, 0, -6], height: 11, snow: true)
        scene.pine(at: [-29, 0, -12], height: 8, snow: true)
        for (spot, size) in [([-8, 7], 1.0), ([18, -2], 0.8), ([-30, 6], 0.9), ([27, 10], 0.7)]
            as [(SIMD2<Float>, Float)] {
            let y = scene.drifts.map { $0.height(x: spot.x, z: spot.y) }.max() ?? 0
            scene.snowman(at: [spot.x, y, spot.y], size: size, hasStickArms: true)
        }
        for spot in [[-19, 12], [-3, 14], [5, 4], [-11, -4], [20, 14], [31, 2]]
            as [SIMD2<Float>] {
            scene.animals.append(Animal(species: .rabbit, home: [spot.x, 0, spot.y]))
        }
        for spot in [[-24, 16], [3, -8], [24, 6]] as [SIMD2<Float>] {
            scene.animals.append(Animal(species: .fox, home: [spot.x, 0, spot.y]))
        }
        scene.lantern(at: [-14, 1.6, 4], color: [1.0, 0.65, 0.3])
        return scene
    }
}
