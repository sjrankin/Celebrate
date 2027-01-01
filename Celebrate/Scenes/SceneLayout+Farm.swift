import simd

extension SceneLayout {
    /// A red barn, silos, a windmill, fields, and fences.
    static func farm() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.01, 0.014, 0.06], skyHorizon: [0.32, 0.17, 0.14],
            moonDirection: [0.5, 0.33, -0.8], moonColor: [1.0, 0.85, 0.6],
            ambient: [0.27, 0.24, 0.28]
        ), seed: 10)
        scene.ground([0.1, 0.14, 0.05])
        scene.house(at: [-15, 0, -12], size: [12, 7, 9], walls: [0.5, 0.07, 0.04],
                    roof: [0.18, 0.16, 0.16], window: [1.0, 0.7, 0.3])
        for x in [-27, -32] as [Float] {
            scene.add(.cylinder, at: [x, 0, -14], size: [4.5, 14, 4.5], color: [0.45, 0.47, 0.5])
            scene.add(.sphere, at: [x, 14, -14], size: [4.5, 3.5, 4.5], color: [0.3, 0.32, 0.36])
        }
        scene.house(at: [19, 0, -10], size: [7, 4.5, 6], walls: [0.62, 0.6, 0.52],
                    roof: [0.16, 0.08, 0.07], window: [1.0, 0.72, 0.35])

        scene.windmill(at: [32, 0, -20])

        // Crop rows.
        for row in 0..<9 {
            for plant in 0..<22 {
                let x = 7 + Float(row) * 3.2
                let z = -2 + Float(plant) * 1.4
                scene.add(.sphere, at: [x, 0.35, z], size: [1, 0.8, 1], color: [0.12, 0.3, 0.07])
            }
        }
        // Fence.
        for index in 0..<16 {
            let x = -40 + Float(index) * 2.4
            scene.add(.box, at: [x, 0.9, 8], size: [0.3, 1.8, 0.3], color: [0.4, 0.28, 0.16])
        }
        for y in [0.8, 1.45] as [Float] {
            scene.add(.box, at: [-22, y, 8], size: [36, 0.2, 0.16], color: [0.4, 0.28, 0.16])
        }
        for spot in [[-8, 0], [-5.5, -1], [-6.7, -0.4], [6, -7], [31, -5]] as [SIMD2<Float>] {
            scene.add(.cylinder, at: [spot.x, 1.1, spot.y], size: [2.2, 2.6, 2.2],
                      color: [0.72, 0.55, 0.18], lean: .pi / 2)
        }
        // Livestock in the near pasture, and ducks on their pond.
        scene.cattle = [[-31, 0, -1], [-23, 0, 3], [-36, 0, 3]]
        scene.horses = [[-35, 0, 17], [-27, 0, 20]]
        for spot in [[-19, 14], [-14, 19], [-21, 22], [-12, 12], [-17, 5]] as [SIMD2<Float>] {
            scene.animals.append(Animal(species: .sheep, home: [spot.x, 0, spot.y]))
        }
        scene.add(.sphere, at: [-1, -0.1, 16], size: [13, 0.34, 10], color: [0.04, 0.13, 0.3])
        // Only the ducks care for the water.
        scene.obstacles.append(.box([-1, 16], half: [6.5, 5]))
        for spot in [[-4, 15], [-1, 18], [1, 14], [3, 17], [-2, 13]] as [SIMD2<Float>] {
            scene.animals.append(Animal(species: .duck, home: [spot.x, 0, spot.y]))
        }
        scene.animals.append(Animal(species: .dog, home: [-7, 0, 5]))
        scene.animals.append(Animal(species: .dog, home: [12, 0, -1], coat: [0.75, 0.6, 0.35]))
        scene.animals.append(Animal(species: .dog, home: [-6, 0, 22], coat: [0.25, 0.16, 0.1]))
        scene.animals.append(Animal(species: .cat, home: [-15, 0, -3], size: 0.35))
        scene.animals.append(Animal(
            species: .cat, home: [26, 0, -5], size: 0.35, coat: [0.5, 0.5, 0.55]
        ))
        scene.lantern(at: [-2, 3, 2], color: [1.0, 0.62, 0.22])
        scene.add(.cylinder, at: [-2, 0, 2], size: [0.3, 2.2, 0.3], color: [0.15, 0.1, 0.06])
        return scene
    }
}
