import simd

extension SceneLayout {
    /// A lakeside celebration with flags, bunting, and a jetty.
    static func independenceDay() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.004, 0.012, 0.075], skyHorizon: [0.16, 0.14, 0.34],
            moonDirection: [0.52, 0.36, -0.77], ambient: [0.26, 0.26, 0.36]
        ), seed: 19)
        scene.ground([0.0, 0.03, 0.09], material: .water)
        let red: SIMD3<Float> = [0.8, 0.03, 0.06]
        let white: SIMD3<Float> = [0.85, 0.85, 0.88]
        let blue: SIMD3<Float> = [0.03, 0.1, 0.55]

        // Grassy banks on either side of the water.
        for side in [-1, 1] as [Float] {
            scene.add(.sphere, at: [side * 34, -0.6, -4], size: [34, 4, 30],
                      color: [0.07, 0.18, 0.07])
            for (x, z) in [(22, 2), (30, -8), (41, -2)] as [(Float, Float)] {
                scene.flag(at: [side * x, 1, z], stripes: (red, white), canton: blue)
            }
            scene.pine(at: [side * 46, 0, -16], height: 11, snow: false)
            scene.lantern(at: [side * 19, 2.4, 8], color: [1.0, 0.7, 0.35])
        }
        // A far shore with a monument.
        scene.add(.box, at: [0, 0.4, -40], size: [120, 0.8, 8], color: [0.05, 0.11, 0.06])
        scene.add(.box, at: [0, 7, -40], size: [2, 14, 2], color: white)
        scene.add(.pyramid, at: [0, 14, -40], size: [2, 2.6, 2], color: white)
        scene.lights.append(PointLight(at: [0, 5, -35], color: [0.9, 0.85, 0.7], reach: 7))
        scene.capitol(at: [-23, 0.8, -40])
        scene.whiteHouse(at: [23, 0.8, -40])
        for x in [-23, 23] as [Float] {
            scene.lights.append(PointLight(at: [x, 4, -33], color: [0.8, 0.75, 0.65], reach: 7))
        }
        scene.hasParade = true
        // Trees behind the middle, and beyond the buildings.
        for index in -10...10 where index != 0 && !(3...6).contains(abs(index)) {
            scene.leafyTree(at: [Float(index) * 5.5, 0.5, -41], height: scene.random.float(3...5),
                            colors: [[0.04, 0.14, 0.07]])
        }
        scene.lights(from: [-30, 11, -14], to: [30, 11, -14], colors: [red, white, [0.1, 0.3, 1]],
                     count: 45)
        for x in [-30, 30] as [Float] { scene.post(at: [x, 0, -14], height: 11) }
        return scene
    }

    private mutating func flag(
        at base: SIMD3<Float>, stripes: (SIMD3<Float>, SIMD3<Float>), canton: SIMD3<Float>
    ) {
        add(.cylinder, at: base, size: [0.22, 9, 0.22], color: [0.7, 0.7, 0.72])
        for stripe in 0..<7 {
            add(.box, at: base + [2.3, 8.7 - Float(stripe) * 0.4, 0], size: [4.4, 0.4, 0.1],
                color: stripe.isMultiple(of: 2) ? stripes.0 : stripes.1)
        }
        add(.box, at: base + [1.05, 8.3, 0.03], size: [1.9, 1.6, 0.12], color: canton)
        lights.append(PointLight(at: base + [2, 6, 3], color: [0.5, 0.45, 0.4], reach: 3))
    }
}
