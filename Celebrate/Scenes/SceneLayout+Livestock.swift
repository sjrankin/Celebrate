import simd

/// Cows and horses. Their heads are along +x.
extension SceneLayout {
    mutating func add(cow: SaucerVisit.Cow) {
        var part = SceneLayout(atmosphere: .none, seed: 0)
        let hide: SIMD3<Float> = [0.8, 0.78, 0.74]
        let black: SIMD3<Float> = [0.03, 0.03, 0.03]
        let pink: SIMD3<Float> = [0.85, 0.5, 0.5]
        part.add(.sphere, at: [0, 1.55, 0], size: [3, 1.75, 1.55], color: hide)
        // Patches, lying just proud of the hide.
        for side in [-1, 1] as [Float] {
            part.add(.sphere, at: [-0.5, 1.8, side * 0.64], size: [1, 0.75, 0.34], color: black)
            part.add(.sphere, at: [0.6, 1.4, side * 0.66], size: [0.7, 0.62, 0.3], color: black)
        }
        part.add(.sphere, at: [0.15, 2.36, 0], size: [1.1, 0.22, 0.85], color: black)
        part.add(.sphere, at: [-0.4, 0.85, 0], size: [0.75, 0.5, 0.65], color: pink)
        part.add(.sphere, at: [1.35, 1.95, 0], size: [1.05, 1.05, 0.85], color: hide)
        part.add(.sphere, at: [1.85, 2.2, 0], size: [1.05, 0.95, 0.9], color: hide)
        part.add(.sphere, at: [2.27, 1.98, 0], size: [0.65, 0.58, 0.72], color: pink)
        for side in [-1, 1] as [Float] {
            part.add(.sphere, at: [2.25, 2.4, side * 0.3], size: [0.13, 0.15, 0.13], color: black)
            part.add(.sphere, at: [1.65, 2.45, side * 0.55], size: [0.25, 0.22, 0.5], color: black)
            part.add(.cone, at: [1.8, 2.6, side * 0.28], size: [0.18, 0.45, 0.18],
                     color: [0.9, 0.85, 0.6])
        }
        part.add(.sphere, at: [-1.55, 1.45, 0], size: [0.16, 1.35, 0.16], color: hide,
                 lean: -0.25)
        part.add(.sphere, at: [-1.72, 0.75, 0], size: [0.28, 0.42, 0.28], color: black)
        part.addHoofedLegs(x: 0.85, z: 0.45, height: 1.1, width: 0.38, color: hide,
                           hoof: black, stride: cow.stride)
        add(part, moved: .placed(
            at: cow.position, size: SIMD3(repeating: cow.size * 0.5), turn: cow.turn,
            lean: cow.lean
        ))
    }

    mutating func add(horse: SaucerVisit.Cow, coat: Int) {
        var part = SceneLayout(atmosphere: .none, seed: 0)
        let coats: [SIMD3<Float>] = [[0.38, 0.17, 0.07], [0.62, 0.55, 0.45], [0.16, 0.09, 0.06]]
        let hide = coats[coat % coats.count]
        let mane: SIMD3<Float> = [0.06, 0.035, 0.02]
        part.add(.sphere, at: [0.15, 2.2, 0], size: [2.9, 1.3, 1.1], color: hide)
        part.add(.sphere, at: [-0.75, 2.3, 0], size: [1.45, 1.35, 1.12], color: hide)
        // Neck rising forward, with the mane along its back.
        part.add(.sphere, at: [1.5, 2.95, 0], size: [0.75, 2.05, 0.65], color: hide, lean: -0.6)
        part.add(.sphere, at: [1.25, 3.1, 0], size: [0.3, 1.95, 0.34], color: mane, lean: -0.6)
        part.add(.sphere, at: [2.35, 3.55, 0], size: [1.3, 0.68, 0.6], color: hide, lean: -0.38)
        for side in [-0.18, 0.18] as [Float] {
            part.add(.cone, at: [2.0, 3.85, side], size: [0.2, 0.52, 0.2], color: mane)
            part.add(.sphere, at: [2.35, 3.72, side * 1.55], size: [0.12, 0.12, 0.1],
                     color: mane)
        }
        part.add(.sphere, at: [-1.65, 1.85, 0], size: [0.42, 1.75, 0.42], color: mane,
                 lean: -0.4)
        part.addHoofedLegs(x: 0.95, z: 0.34, height: 1.9, width: 0.3, color: hide,
                           hoof: mane, stride: horse.stride * 1.3)
        add(part, moved: .placed(
            at: horse.position, size: SIMD3(repeating: 0.46), turn: horse.turn
        ))
    }

    /// Four round legs, diagonal pairs stepping together.
    private mutating func addHoofedLegs(
        x: Float, z: Float, height: Float, width: Float, color: SIMD3<Float>,
        hoof: SIMD3<Float>, stride: Float
    ) {
        for side in [-z, z] {
            for end in [-x, x] {
                let step = end * side > 0 ? stride * 0.3 : -stride * 0.3
                add(.cylinder, at: [end + step, 0.1, side], size: [width, height, width],
                    color: color)
                add(.sphere, at: [end + step, 0.16, side],
                    size: [width * 1.25, 0.32, width * 1.25], color: hoof)
            }
        }
    }
}
