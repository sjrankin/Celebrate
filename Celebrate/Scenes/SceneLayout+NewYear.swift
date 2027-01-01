import simd

extension SceneLayout {
    /// A city skyline across the water.
    static func newYear() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.004, 0.006, 0.03], skyHorizon: [0.07, 0.04, 0.13],
            ambient: [0.1, 0.11, 0.18]
        ), seed: 1)
        scene.ground([0.01, 0.02, 0.05], material: .water)
        for index in -13...13 {
            let x = Float(index) * 4.6 + scene.random.float(-1...1)
            let z = scene.random.float(-36 ... -24)
            let height = scene.random.float(5...18) * (abs(index) < 4 ? 1.15 : 0.85)
            let width = scene.random.float(2.8...4.2)
            scene.add(.box, at: [x, height / 2, z], size: [width, height, width],
                      color: [0.06, 0.07, 0.12])
            for floor in 1..<Int(height / 1.2) {
                for column in -1...1 where scene.random.float(0...1) < 0.45 {
                    let warm: SIMD3<Float> = scene.random.float(0...1) < 0.7
                        ? [0.9, 0.65, 0.25] : [0.4, 0.65, 0.9]
                    scene.add(.box,
                              at: [x + Float(column) * width * 0.28, Float(floor) * 1.2,
                                   z + width / 2],
                              size: [width * 0.14, 0.5, 0.06], color: warm, material: .glow)
                }
            }
        }
        // A lighthouse off to the right, nearer than the city.
        scene.lighthouse = [33, 0, 2]
        // A clock tower counting down in the middle.
        scene.add(.box, at: [0, 9, -20], size: [4, 18, 4], color: [0.16, 0.13, 0.11])
        scene.add(.cone, at: [0, 18, -20], size: [6, 6, 6], color: [0.1, 0.12, 0.2])
        scene.clock(at: [0, 15, -18])
        scene.lights.append(PointLight(at: [0, 13, -15], color: [1.0, 0.8, 0.45], reach: 7))
        for x in [-24, -12, 12, 24] as [Float] {
            scene.lights.append(PointLight(at: [x, 3, -19], color: [0.5, 0.35, 0.7], reach: 8))
        }
        return scene
    }

    /// A clock face showing five minutes to midnight, with dark hands on a soft glow.
    private mutating func clock(at center: SIMD3<Float>) {
        let black: SIMD3<Float> = [0, 0, 0]
        add(.sphere, at: center - [0, 0, 0.15], size: [3.8, 3.8, 0.3], color: black)
        // Dim enough that its glow does not wash over the hands.
        add(.sphere, at: center, size: [3.4, 3.4, 0.4], color: [0.55, 0.48, 0.3],
            material: .glow)
        let front = center + [0, 0, 0.3]
        for hour in 0..<12 {
            let angle = Float(hour) / 12 * 2 * .pi
            add(.box, at: front + [sin(angle) * 1.4, cos(angle) * 1.4, 0],
                size: [0.12, 0.34, 0.1], color: black, lean: -angle)
        }
        let hands: [(angle: Float, length: Float, width: Float)] = [
            (-.pi / 72, 1.0, 0.34), (-.pi / 6, 1.45, 0.22),
        ]
        for hand in hands {
            let along = SIMD3<Float>(sin(hand.angle), cos(hand.angle), 0)
            add(.box, at: front + along * (hand.length / 2 - 0.1),
                size: [hand.width, hand.length, 0.1], color: black, lean: -hand.angle)
        }
        add(.sphere, at: front, size: [0.4, 0.4, 0.2], color: black)
    }
}
