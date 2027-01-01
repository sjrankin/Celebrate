import simd

extension SceneLayout {
    /// Crooked dead trees, graves, and a sagging cabin, with things watching from the dark.
    static func hauntedForest() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.004, 0.006, 0.018], skyHorizon: [0.05, 0.11, 0.09],
            moonDirection: [0.32, 0.34, -0.88], moonColor: [0.75, 0.95, 0.8],
            ambient: [0.1, 0.15, 0.17]
        ), seed: 31)
        scene.ground([0.025, 0.045, 0.035])

        for _ in 0..<130 {
            let x = scene.random.float(-62...62)
            let z = scene.random.float(-52...12)
            // A clearing in the middle, and the path to it.
            if (x * x / 300 + z * z / 170 < 1) || (abs(x) < 10 && z > 0) { continue }
            scene.deadTree(at: [x, 0, z], height: scene.random.float(6...13))
        }

        // The cabin nobody lives in, with one sick light on.
        scene.add(.box, at: [-8, 2, -17], size: [7, 4, 5], color: [0.07, 0.055, 0.05],
                  lean: 0.05)
        scene.add(.cone, at: [-8.1, 3.9, -17], size: [10, 3.4, 8], color: [0.035, 0.03, 0.04],
                  lean: -0.09)
        scene.add(.box, at: [-9.5, 2.2, -14.4], size: [1.3, 1.2, 0.1], color: [0.07, 0.13, 0.04],
                  material: .glow)
        scene.watcher = [-9.5, 2.25, -14.3]
        scene.add(.box, at: [-6.6, 1.3, -14.4], size: [1.4, 2.6, 0.1], color: [0.01, 0.01, 0.01])
        scene.lights.append(PointLight(at: [-9, 2.5, -12], color: [0.3, 0.6, 0.15], reach: 5))

        for _ in 0..<11 {
            let x = scene.random.float(3...17)
            let z = scene.random.float(-9...3)
            scene.add(.box, at: [x, 0.9, z], size: [1.2, 1.8, 0.35], color: [0.17, 0.2, 0.21],
                      turn: scene.random.float(-0.3...0.3), lean: scene.random.float(-0.25...0.25))
        }

        scene.ghosts = [[-14, 3.2, -4], [9, 4, -11], [18, 2.8, 2], [-4, 5, -26]]
        scene.placeEyes(count: 8)
        // In front of the fog, where black cats can be made out.
        for spot in [[-17, 17], [-4, 19], [12, 18]] as [SIMD2<Float>] {
            scene.animals.append(Animal(species: .cat, home: [spot.x, 0, spot.y], size: 1.3))
        }
        return scene
    }

    /// A leafless tree: a leaning trunk with limbs that fork and claw.
    private mutating func deadTree(at base: SIMD3<Float>, height: Float) {
        let bark: SIMD3<Float> = [0.075, 0.062, 0.06]

        /// Adds one tapering limb from `start` and returns where it ends.
        func limb(from start: SIMD3<Float>, length: Float, width: Float, lean: Float)
            -> SIMD3<Float> {
            add(.cylinder, at: start, size: [width, length, width], color: bark, lean: lean)
            let end = start + SIMD3<Float>(-sin(lean), cos(lean), 0) * length
            limbs.append(Limb(start: start, end: end, width: width))
            return end
        }

        var lean = random.float(-0.2...0.2)
        var top = base
        // The trunk kinks as it rises.
        for segment in 0..<3 {
            let width = height * (0.1 - Float(segment) * 0.024)
            top = limb(from: top, length: height * 0.28, width: width, lean: lean)
            let side: Float = (segment.isMultiple(of: 2) ? 1 : -1)
            let reach = lean + side * random.float(0.7...1.3)
            let elbow = limb(
                from: top, length: height * random.float(0.18...0.3), width: width * 0.45,
                lean: reach
            )
            _ = limb(from: elbow, length: height * 0.16, width: width * 0.22,
                     lean: reach + side * random.float(-0.9...0.9))
            lean += random.float(-0.45...0.45)
        }
        _ = limb(from: top, length: height * 0.2, width: height * 0.025, lean: lean)
    }
}
