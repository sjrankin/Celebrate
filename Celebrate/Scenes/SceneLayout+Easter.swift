import simd

extension SceneLayout {
    /// Painted eggs, rabbits, and tulips in a spring meadow.
    static func easter() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.02, 0.03, 0.11], skyHorizon: [0.3, 0.3, 0.46],
            moonDirection: [0.44, 0.38, -0.81], ambient: [0.36, 0.34, 0.42]
        ), seed: 18)
        scene.ground([0.1, 0.22, 0.08])
        let pastels: [SIMD3<Float>] = [
            [0.95, 0.5, 0.65], [0.5, 0.7, 0.95], [0.98, 0.85, 0.35], [0.65, 0.5, 0.9],
            [0.5, 0.85, 0.6],
        ]
        let eggs: [SIMD2<Float>] = [[0, -8], [-13, -4], [13, -5], [-24, -10], [25, -9],
                                    [-7, 4], [8, 6], [-19, 7], [20, 5]]
        for (index, spot) in eggs.enumerated() {
            let size: Float = index == 0 ? 7 : scene.random.float(2...3.6)
            let color = pastels[index % pastels.count]
            let band = pastels[(index + 2) % pastels.count]
            scene.add(.sphere, at: [spot.x, size * 0.68, spot.y], size: [size, size * 1.36, size],
                      color: color)
            for (height, width) in [(0.45, 0.955), (0.68, 1.02), (0.92, 0.955)] as [(Float, Float)] {
                scene.add(.sphere, at: [spot.x, size * height, spot.y],
                          size: [size * width, size * 0.13, size * width], color: band)
            }
        }
        for (index, spot) in ([[-9, 9], [5, 10], [-16, -1], [17, 0], [29, 6]]
                              as [SIMD2<Float>]).enumerated() {
            scene.animals.append(Animal(
                species: .rabbit, home: [spot.x, 0, spot.y], size: 1.6,
                coat: index.isMultiple(of: 2) ? [0.85, 0.83, 0.8] : [0.5, 0.36, 0.25]
            ))
        }
        scene.dropsEggs = true
        for _ in 0..<220 {
            let x = scene.random.float(-45...45)
            let z = scene.random.float(-24...16)
            let color = pastels.randomElement(using: &scene.random) ?? [1, 1, 1]
            scene.add(.cylinder, at: [x, 0, z], size: [0.1, 0.8, 0.1], color: [0.08, 0.28, 0.08])
            scene.add(.sphere, at: [x, 0.95, z], size: [0.45, 0.6, 0.45], color: color)
        }
        for x in [-40, -31, 33, 42] as [Float] {
            scene.leafyTree(at: [x, 0, -20], height: 10,
                            colors: [[1.0, 0.75, 0.82], [0.98, 0.95, 0.7]])
        }
        for x in [-18, 18] as [Float] {
            scene.post(at: [x, 0, 10], height: 3)
            scene.lantern(at: [x, 4, 10], color: [1.0, 0.85, 0.55])
        }
        scene.lights.append(PointLight(at: [0, 7, 2], color: [0.9, 0.7, 0.6], reach: 7))
        return scene
    }
}
