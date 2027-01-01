import simd

extension SceneLayout {
    /// Adds a creature where its wandering has taken it. Heads are along +x.
    mutating func add(_ animal: Animal, index: Int, seed: UInt64, time: Float,
                      drifts: [Drift]) {
        var walk = animal.walk(index: index, seed: seed, time: time)
        let spot = walk.position
        walk.position.y += drifts.map { $0.height(x: spot.x, z: spot.z) }.max() ?? 0

        var part = SceneLayout(atmosphere: .none, seed: 0)
        var size = animal.size
        switch animal.species {
        case .sheep:
            part.addSheep(stride: walk.stride)
            // Sheep stand a little over half as high as a cow.
            size *= 0.4
        case .duck:
            part.addDuck()
            size *= 0.45
            // Ducks waddle.
            walk.lean = walk.stride * 0.22
        case .rabbit:
            part.addRabbit(fur: animal.coat ?? [0.5, 0.42, 0.36])
            walk.position.y += abs(walk.stride) * 0.7
        case .fox:
            part.addFox(stride: walk.stride)
        case .cat:
            part.addCat(stride: walk.stride, time: time + Float(index),
                        coat: animal.coat, isStriped: animal.isStriped)
        case .bear:
            part.addBear(stride: walk.stride)
        case .lion:
            // Every other one wears a mane.
            part.addLion(stride: walk.stride, hasMane: index % 2 == 0)
        case .tiger:
            part.addTiger(stride: walk.stride)
        case .giraffe:
            part.addGiraffe(stride: walk.stride)
        case .gazelle:
            part.addGazelle(stride: walk.stride)
        case .dog:
            size *= 0.42
            part.addDog(stride: walk.stride, time: time + Float(index),
                        coat: animal.coat ?? [0.55, 0.32, 0.12])
        }
        add(part, moved: .placed(
            at: walk.position, size: SIMD3(repeating: size), turn: walk.turn, lean: walk.lean
        ))
    }

    mutating func legs(
        x: Float, z: Float, height: Float, width: Float, color: SIMD3<Float>, stride: Float
    ) {
        for side in [-z, z] {
            for end in [-x, x] {
                let step = end * side > 0 ? stride * 0.25 : -stride * 0.25
                add(.cylinder, at: [end + step, 0.05, side], size: [width, height, width],
                    color: color)
                add(.sphere, at: [end + step + 0.04, 0.1, side],
                    size: [width * 1.4, 0.2, width * 1.3], color: color)
            }
        }
    }

    private mutating func addSheep(stride: Float) {
        let wool: SIMD3<Float> = [0.86, 0.84, 0.78]
        let face: SIMD3<Float> = [0.07, 0.06, 0.06]
        add(.sphere, at: [0, 1.4, 0], size: [2.3, 1.6, 1.6], color: wool)
        for x in [-0.6, 0.1, 0.7] as [Float] {
            add(.sphere, at: [x, 1.9, 0], size: [0.9, 0.8, 1.1], color: wool)
        }
        add(.sphere, at: [1.3, 1.8, 0], size: [0.8, 0.7, 0.65], color: face)
        for side in [-0.38, 0.38] as [Float] {
            add(.sphere, at: [1.15, 2.05, side], size: [0.25, 0.18, 0.4], color: face)
        }
        legs(x: 0.65, z: 0.42, height: 0.85, width: 0.24, color: face, stride: stride)
    }

    private mutating func addDuck() {
        let white: SIMD3<Float> = [0.9, 0.88, 0.8]
        let orange: SIMD3<Float> = [1.0, 0.45, 0.02]
        add(.sphere, at: [0, 0.55, 0], size: [1.3, 0.75, 0.85], color: white)
        add(.cone, at: [-0.6, 0.65, 0], size: [0.35, 0.5, 0.45], color: white, lean: 0.9)
        add(.sphere, at: [0.45, 0.85, 0], size: [0.4, 0.65, 0.38], color: white, lean: -0.3)
        add(.sphere, at: [0.57, 1.12, 0], size: [0.55, 0.55, 0.5], color: white)
        add(.sphere, at: [0.9, 1.06, 0], size: [0.42, 0.15, 0.3], color: orange)
        for side in [-0.18, 0.18] as [Float] {
            add(.sphere, at: [0.74, 1.2, side * 1.2], size: [0.1, 0.1, 0.1],
                color: [0.02, 0.02, 0.02])
            add(.sphere, at: [0.1, 0.12, side], size: [0.4, 0.2, 0.22], color: orange)
        }
    }

    private mutating func addRabbit(fur: SIMD3<Float>) {
        add(.sphere, at: [0, 0.6, 0], size: [1.2, 0.95, 0.8], color: fur)
        add(.sphere, at: [0.6, 1.1, 0], size: [0.68, 0.64, 0.6], color: fur)
        add(.sphere, at: [-0.65, 0.7, 0], size: [0.4, 0.4, 0.4], color: [0.95, 0.95, 0.95])
        for side in [-0.17, 0.17] as [Float] {
            add(.sphere, at: [0.45, 1.75, side], size: [0.2, 0.9, 0.18], color: fur)
            add(.sphere, at: [0.9, 1.18, side], size: [0.1, 0.1, 0.1], color: [0.02, 0.01, 0.01])
            add(.sphere, at: [0.35, 0.14, side * 1.7], size: [0.72, 0.26, 0.24], color: fur)
        }
    }

    private mutating func addFox(stride: Float) {
        let coat: SIMD3<Float> = [0.8, 0.24, 0.02]
        let white: SIMD3<Float> = [0.92, 0.9, 0.86]
        let dark: SIMD3<Float> = [0.07, 0.035, 0.025]
        add(.sphere, at: [0, 1.15, 0], size: [2.2, 0.9, 0.8], color: coat)
        add(.sphere, at: [0.75, 1.0, 0], size: [0.8, 0.65, 0.65], color: white)
        add(.sphere, at: [1.3, 1.65, 0], size: [0.85, 0.72, 0.7], color: coat)
        add(.cone, at: [1.55, 1.55, 0], size: [0.42, 0.75, 0.42], color: white, lean: -.pi / 2)
        add(.sphere, at: [2.28, 1.55, 0], size: [0.16, 0.16, 0.16], color: dark)
        for side in [-0.23, 0.23] as [Float] {
            add(.cone, at: [1.2, 1.9, side], size: [0.34, 0.6, 0.3], color: dark)
            add(.sphere, at: [1.68, 1.76, side], size: [0.11, 0.11, 0.11], color: dark)
        }
        add(.sphere, at: [-1.55, 1.4, 0], size: [1.5, 0.6, 0.55], color: coat, lean: -0.35)
        add(.sphere, at: [-2.25, 1.65, 0], size: [0.6, 0.45, 0.45], color: white, lean: -0.35)
        legs(x: 0.65, z: 0.25, height: 0.85, width: 0.2, color: dark, stride: stride)
    }

    /// A cat with its tail up and its eyes alight. Black unless given another coat.
    private mutating func addCat(
        stride: Float, time: Float, coat: SIMD3<Float>?, isStriped: Bool
    ) {
        let fur = coat ?? [0.022, 0.018, 0.03]
        if isStriped {
            addStripes(at: [0, 0.95, 0], body: [1.7, 0.85, 0.7], color: fur * 0.18,
                       offsets: [-0.55, -0.27, 0.02, 0.3])
        }
        add(.sphere, at: [0, 0.95, 0], size: [1.7, 0.85, 0.7], color: fur)
        add(.sphere, at: [0.9, 1.5, 0], size: [0.8, 0.72, 0.72], color: fur)
        for side in [-0.24, 0.24] as [Float] {
            add(.cone, at: [0.85, 1.75, side], size: [0.3, 0.48, 0.3], color: fur)
            add(.sphere, at: [1.28, 1.57, side * 0.65], size: [0.1, 0.15, 0.13],
                color: [0.7, 1.0, 0.1], material: .glow)
        }
        let sway = sin(time * 2) * 0.25
        add(.sphere, at: [-0.95, 1.55, 0], size: [0.22, 1.35, 0.22], color: fur,
            lean: 0.45 + sway * 0.5)
        add(.sphere, at: [-1.15 - sway * 0.4, 2.3, 0], size: [0.2, 0.7, 0.2], color: fur,
            lean: sway)
        legs(x: 0.5, z: 0.2, height: 0.75, width: 0.18, color: fur, stride: stride)
    }

    private mutating func addDog(stride: Float, time: Float, coat: SIMD3<Float>) {
        let dark = coat * 0.4
        add(.sphere, at: [0, 1.3, 0], size: [2.2, 1.05, 0.95], color: coat)
        add(.sphere, at: [0.75, 1.35, 0], size: [0.9, 1.05, 0.9], color: coat)
        add(.sphere, at: [1.35, 2.05, 0], size: [0.95, 0.88, 0.82], color: coat)
        add(.sphere, at: [1.85, 1.9, 0], size: [0.72, 0.46, 0.5], color: coat)
        add(.sphere, at: [2.2, 1.98, 0], size: [0.18, 0.18, 0.2], color: [0.02, 0.01, 0.01])
        for side in [-0.42, 0.42] as [Float] {
            // Floppy ears and bright eyes.
            add(.sphere, at: [1.2, 1.98, side], size: [0.38, 0.8, 0.18], color: dark)
            add(.sphere, at: [1.76, 2.2, side * 0.55], size: [0.12, 0.13, 0.11],
                color: [0.02, 0.01, 0.01])
        }
        // A wagging tail.
        add(.sphere, at: [-1.25, 1.9, sin(time * 9) * 0.22], size: [0.24, 1.0, 0.24],
            color: coat, lean: 0.7)
        legs(x: 0.72, z: 0.3, height: 0.95, width: 0.27, color: coat, stride: stride)
    }
}
