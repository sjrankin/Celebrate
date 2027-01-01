import simd

extension SceneLayout {
    /// Where each cow likes to graze.
    static let launchPadPasture: [SIMD3<Float>] = [
        [6, 0, 6], [13, 0, 12], [19, 0, 3], [27, 0, 9], [11, 0, -2], [33, 0, 2],
    ]

    static let launchPadPosition: SIMD3<Float> = [-20, 1, -12]

    /// A rocket at its pad, the assembly building, and a pasture next door.
    static func launchPad() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.006, 0.012, 0.055], skyHorizon: [0.17, 0.2, 0.34],
            moonDirection: [0.48, 0.4, -0.78], ambient: [0.25, 0.27, 0.36]
        ), seed: 20)
        scene.ground([0.07, 0.14, 0.07])
        let concrete: SIMD3<Float> = [0.35, 0.35, 0.37]
        let steel: SIMD3<Float> = [0.5, 0.12, 0.08]

        // Pad and the road the rockets roll out on.
        let pad = launchPadPosition
        scene.pad = pad
        scene.add(.box, at: [pad.x, 0.5, pad.z], size: [15, 1, 11], color: concrete)
        scene.add(.box, at: [pad.x - 30, 0.05, pad.z], size: [46, 0.1, 6], color: concrete * 0.6)

        // Service tower.
        let tower = pad + [6, -1, -1]
        for x in [-1.3, 1.3] as [Float] {
            for z in [-1.3, 1.3] as [Float] {
                scene.add(.box, at: tower + [x, 13, z], size: [0.35, 26, 0.35], color: steel)
            }
        }
        for level in 1...8 {
            let y = Float(level) * 3.2
            scene.add(.box, at: tower + [0, y, 0], size: [3, 0.25, 3], color: steel)
            scene.add(.box, at: tower + [0, y - 1.6, 1.3], size: [0.18, 4, 0.18], color: steel,
                      lean: level.isMultiple(of: 2) ? 0.7 : -0.7)
        }
        scene.add(.sphere, at: tower + [0, 26.6, 0], size: [0.7, 0.7, 0.7], color: [1, 0.1, 0.1],
                  material: .twinkle)

        // Floodlights.
        for x in [-33, -8] as [Float] {
            scene.add(.cylinder, at: [x, 0, -4], size: [0.35, 6, 0.35], color: concrete)
            scene.add(.box, at: [x, 6.2, -4], size: [1.6, 0.8, 0.6], color: [1, 0.97, 0.85],
                      material: .glow)
            scene.lights.append(PointLight(at: [x, 7, -2], color: [0.9, 0.9, 0.8], reach: 11))
        }

        // The vehicle assembly building, with its flag.
        scene.add(.box, at: [28, 9, -30], size: [17, 18, 11], color: [0.62, 0.63, 0.66])
        scene.add(.box, at: [28, 7, -24.4], size: [3, 13, 0.1], color: [0.2, 0.22, 0.26])
        for stripe in 0..<7 {
            scene.add(.box, at: [23.5, 15.5 - Float(stripe) * 0.6, -24.4], size: [6, 0.6, 0.1],
                      color: stripe.isMultiple(of: 2) ? [0.75, 0.04, 0.06] : [0.85, 0.85, 0.88])
        }
        scene.add(.box, at: [21.8, 14.6, -24.3], size: [2.6, 2.4, 0.12], color: [0.03, 0.1, 0.5])
        scene.lights.append(PointLight(at: [28, 12, -18], color: [0.7, 0.72, 0.8], reach: 9))
        // Fuel tanks and low buildings.
        for x in [-45, -39] as [Float] {
            scene.add(.sphere, at: [x, 4, -28], size: [5, 5, 5], color: [0.8, 0.82, 0.85])
            scene.add(.cylinder, at: [x, 0, -28], size: [1.2, 2, 1.2], color: concrete)
        }
        for x in [4, 12, 43] as [Float] {
            scene.add(.box, at: [x, 1.6, -30], size: [6, 3.2, 5], color: [0.3, 0.32, 0.38])
            scene.add(.box, at: [x, 2, -27.4], size: [4, 0.8, 0.1], color: [1, 0.8, 0.4],
                      material: .glow)
        }

        // The pasture, fenced off from the pad.
        scene.pasture = launchPadPasture
        for index in 0..<18 {
            let x = 1 + Float(index) * 2.4
            scene.add(.box, at: [x, 0.8, -8], size: [0.25, 1.6, 0.25], color: [0.35, 0.24, 0.14])
        }
        for y in [0.7, 1.35] as [Float] {
            scene.add(.box, at: [21.4, y, -8], size: [41, 0.15, 0.12], color: [0.35, 0.24, 0.14])
        }
        scene.lights.append(PointLight(at: [18, 8, 16], color: [0.5, 0.55, 0.65], reach: 10))
        return scene
    }
}
