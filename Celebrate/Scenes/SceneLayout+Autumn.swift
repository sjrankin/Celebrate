import simd

extension SceneLayout {
    /// Turning leaves, hay bales, and a barn.
    static func autumn() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.015, 0.012, 0.05], skyHorizon: [0.32, 0.13, 0.05],
            moonDirection: [0.5, 0.25, -0.8], moonColor: [1.0, 0.65, 0.3],
            ambient: [0.3, 0.22, 0.2]
        ), seed: 5)
        scene.ground([0.2, 0.12, 0.04])
        let leaves: [SIMD3<Float>] = [[0.8, 0.22, 0.04], [0.9, 0.5, 0.05], [0.55, 0.08, 0.04]]
        for _ in 0..<34 {
            let x = scene.random.float(-55...55)
            let z = scene.random.float(-42...0)
            // Open fields for the animals, and a clear view of the silo behind the barn.
            if (abs(x) < 40 && z > -14) || (abs(x) < 23 && z > -30) { continue }
            scene.leafyTree(at: [x, 0, z], height: scene.random.float(6...11), colors: leaves)
        }
        scene.house(at: [0, 0, -18], size: [12, 7, 8], walls: [0.4, 0.07, 0.05],
                    roof: [0.14, 0.1, 0.09], window: [1.0, 0.7, 0.3])
        // The silo, banded and domed, beside and behind the barn.
        let silo: SIMD3<Float> = [13, 0, -23]
        scene.add(.cylinder, at: silo, size: [5, 12, 5], color: [0.5, 0.52, 0.56])
        scene.add(.sphere, at: silo + [0, 12, 0], size: [5.1, 4, 5.1], color: [0.6, 0.12, 0.08])
        for y in [3, 6, 9] as [Float] {
            scene.add(.cylinder, at: silo + [0, y, 0], size: [5.2, 0.3, 5.2],
                      color: [0.28, 0.29, 0.32])
        }
        scene.lights.append(PointLight(at: silo + [3, 10, 8], color: [0.7, 0.5, 0.3], reach: 7))

        scene.cattle = [[-23, 0, 1], [-31, 0, 7], [-20, 0, 10], [-34, 0, -4]]
        scene.horses = [[22, 0, 4], [31, 0, 9], [30, 0, -4]]

        for spot in [[-10, -2], [-7, -3], [-8.5, -2.5], [11, 0], [14, -2]] as [SIMD2<Float>] {
            scene.add(.cylinder, at: [spot.x, 1.1, spot.y], size: [2.2, 2.6, 2.2],
                      color: [0.75, 0.55, 0.15], lean: .pi / 2)
        }
        for _ in 0..<22 {
            let x = scene.random.float(-20...20)
            let z = scene.random.float(2...14)
            let size = scene.random.float(0.8...1.8)
            scene.add(.sphere, at: [x, size * 0.4, z], size: [size, size * 0.8, size],
                      color: [0.95, 0.38, 0.02])
            scene.add(.cylinder, at: [x, size * 0.75, z], size: [0.18, 0.4, 0.18],
                      color: [0.2, 0.25, 0.05])
        }
        for x in [-15, 15] as [Float] {
            scene.lantern(at: [x, 3, 4], color: [1.0, 0.6, 0.2])
            scene.add(.cylinder, at: [x, 0, 4], size: [0.3, 2.2, 0.3], color: [0.15, 0.1, 0.06])
        }
        // Two orange cats and two tabbies.
        for (index, spot) in ([[-13, 7], [-4.5, 6], [5.5, 6], [14, 7]] as [SIMD2<Float>])
            .enumerated() {
            let isTabby = index >= 2
            scene.animals.append(Animal(
                species: .cat, home: [spot.x, 0, spot.y], size: 0.5,
                coat: isTabby ? [0.34, 0.25, 0.16] : [0.9, 0.38, 0.03], isStriped: isTabby
            ))
        }
        return scene
    }
}
