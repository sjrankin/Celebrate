import simd

extension SceneLayout {
    /// A maypole with dancers and ribbons, banners, and flowers.
    static func mayDay() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.02, 0.03, 0.12], skyHorizon: [0.35, 0.22, 0.36],
            ambient: [0.4, 0.38, 0.42]
        ), seed: 40)
        scene.ground([0.1, 0.2, 0.07])
        // The maypole, crowned with flowers.
        scene.add(.cylinder, at: [0, 0, -6], size: [0.7, 15, 0.7], color: [0.85, 0.82, 0.76])
        let blooms: [SIMD3<Float>] = [[1.0, 0.2, 0.4], [1.0, 0.8, 0.1], [0.95, 0.95, 0.95],
                                      [0.55, 0.25, 0.9]]
        for index in 0..<16 {
            let angle = Float(index) / 16 * 2 * .pi
            scene.add(.sphere, at: [cos(angle) * 1.2, 14.6, -6 + sin(angle) * 1.2],
                      size: [0.8, 0.7, 0.8], color: blooms[index % blooms.count])
        }
        scene.add(.sphere, at: [0, 15.5, -6], size: [1, 1, 1], color: [1.0, 0.75, 0.1])
        scene.maypole = [0, 14.6, -6]
        scene.dancers += Dancer.ring(10, around: [0, 0, -6], radius: 7, speed: 0.3,
                                     coats: blooms, holding: .ribbon)
        // Banners for the workers, each with a gear.
        for (index, x) in ([-30, -21, 21, 30] as [Float]).enumerated() {
            let cloth: SIMD3<Float> = index % 2 == 0 ? [0.8, 0.04, 0.05] : [0.1, 0.3, 0.7]
            let gold: SIMD3<Float> = [0.95, 0.85, 0.3]
            for side in [-3, 3] as [Float] { scene.post(at: [x + side, 0, -14], height: 9) }
            scene.add(.box, at: [x, 7, -14], size: [6, 3.2, 0.15], color: cloth)
            for tooth in 0..<8 {
                let angle = Float(tooth) / 8 * 2 * .pi
                scene.add(.box, at: [x + cos(angle), 7 + sin(angle), -13.85],
                          size: [0.45, 0.45, 0.1], color: gold, lean: angle)
            }
            scene.add(.sphere, at: [x, 7, -13.85], size: [1.8, 1.8, 0.15], color: gold)
            scene.add(.sphere, at: [x, 7, -13.75], size: [0.7, 0.7, 0.15], color: cloth)
        }
        for _ in 0..<110 {
            let x = scene.random.float(-40...40)
            let z = scene.random.float(-22...15)
            if abs(x) < 11 && z > -17 && z < 5 { continue }
            scene.add(.cylinder, at: [x, 0, z], size: [0.1, 0.9, 0.1], color: [0.05, 0.25, 0.08])
            scene.add(.sphere, at: [x, 1, z], size: [0.7, 0.5, 0.7],
                      color: blooms[Int(scene.random.next() % UInt64(blooms.count))])
        }
        for x in [-36, -26, 26, 36] as [Float] {
            scene.leafyTree(at: [x, 0, -22], height: 9,
                            colors: [[0.1, 0.3, 0.1], [0.16, 0.38, 0.12]])
        }
        for x in [-14, 14] as [Float] {
            scene.post(at: [x, 0, 6], height: 5)
            scene.lantern(at: [x, 6, 6], color: [1.0, 0.75, 0.4])
        }
        scene.lights.append(PointLight(at: [0, 9, 4], color: [0.9, 0.75, 0.55], reach: 10))
        return scene
    }
}
