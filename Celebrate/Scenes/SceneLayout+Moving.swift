import simd

extension SceneLayout {
    /// Balloons, the rocket, the saucer, and the cows as they are at this moment.
    func moving(
        seed: UInt64, time: Float, timing: EventTiming = .normal
    ) -> MovingContent {
        var content = MovingContent()
        var solids = SceneLayout(atmosphere: .none, seed: 0)
        if !balloons.isEmpty {
            solids.instances = balloons.instances(seed: seed, time: time, timing: timing)
        }
        if let pad {
            let rocket = PadRocket.state(seed: seed, time: time, timing: timing)
            solids.add(padRocket: rocket, at: pad)
            content.sprites += .exhaust(
                of: rocket, at: pad, time: time, fadeTime: timing.rollOutStart
            )
            if rocket.flame > 0 && rocket.isPresent {
                content.lights.append(PointLight(
                    at: pad + rocket.offset + [0, 1, 4],
                    color: SIMD3<Float>(2.2, 1.2, 0.4) * rocket.flame, reach: 14
                ))
            }
        }
        if !pasture.isEmpty {
            let visit = SaucerVisit.state(
                seed: seed, time: time, pasture: pasture, timing: timing
            )
            for cow in visit.cows { solids.add(cow: cow) }
            if let saucer = visit.saucer {
                solids.add(saucerAt: saucer, time: time)
                content.lights.append(PointLight(
                    at: saucer + [0, 4, 5], color: [0.5, 0.8, 0.9], reach: 7
                ))
                if let foot = visit.beam {
                    let height = saucer.y - 0.5
                    content.beams.append(MeshInstance(
                        model: .placed(at: [foot.x, 0, foot.z], size: [7, height, 7]),
                        color: [1.0, 0.82, 0.15, 1], options: .zero
                    ))
                    content.lights.append(PointLight(
                        at: foot + [0, 2, 0], color: [1.6, 1.25, 0.2], reach: 5
                    ))
                }
            }
        }
        solids.addHaunts(ghosts: ghosts, eyes: eyes, time: time)
        content.instances = solids.instances
        return content
    }

    /// Copies another layout's solids in, moved as one piece.
    private mutating func add(_ part: SceneLayout, moved transform: float4x4) {
        for (kind, solids) in part.instances {
            instances[kind, default: []] += solids.map { solid in
                var copy = solid
                copy.model = transform * solid.model
                return copy
            }
        }
    }

    private mutating func add(cow: SaucerVisit.Cow) {
        var part = SceneLayout(atmosphere: .none, seed: 0)
        let hide: SIMD3<Float> = [0.8, 0.78, 0.74]
        let black: SIMD3<Float> = [0.03, 0.03, 0.03]
        let swing = cow.stride * 0.3
        part.add(.box, at: [0, 1.5, 0], size: [2.6, 1.4, 1.2], color: hide)
        for (x, y, width) in [(-0.6, 1.7, 0.8), (0.55, 1.3, 0.65)] as [(Float, Float, Float)] {
            part.add(.sphere, at: [x, y, 0], size: [width, width * 0.8, 1.3], color: black)
        }
        part.add(.box, at: [1.65, 2.1, 0], size: [0.9, 0.9, 0.8], color: hide)
        part.add(.box, at: [2.15, 1.9, 0], size: [0.4, 0.45, 0.65], color: [0.85, 0.5, 0.5])
        for side in [-0.5, 0.5] as [Float] {
            part.add(.cone, at: [1.55, 2.5, side * 0.6], size: [0.22, 0.45, 0.22],
                     color: [0.9, 0.85, 0.6])
            for x in [-0.95, 0.95] as [Float] {
                // Diagonal legs step together.
                let step = x * side > 0 ? swing : -swing
                part.add(.box, at: [x + step, 0.45, side * 0.8], size: [0.35, 0.9, 0.35],
                         color: black)
            }
        }
        add(part, moved: .placed(
            at: cow.position, size: SIMD3(repeating: cow.size * 0.5), turn: cow.turn, lean: cow.lean
        ))
    }

    private mutating func add(saucerAt position: SIMD3<Float>, time: Float) {
        var part = SceneLayout(atmosphere: .none, seed: 0)
        let silver: SIMD3<Float> = [0.6, 0.65, 0.72]
        part.add(.sphere, at: [0, 0, 0], size: [9, 1.7, 9], color: silver)
        part.add(.sphere, at: [0, 0.8, 0], size: [4, 2.6, 4], color: [0.15, 0.55, 0.6],
                 material: .glow)
        part.add(.sphere, at: [0, -0.7, 0], size: [3, 0.7, 3], color: [0.9, 0.7, 0.2],
                 material: .glow)
        let colors: [SIMD3<Float>] = [[1, 0.2, 0.2], [0.2, 1, 0.4], [1, 0.85, 0.2]]
        for index in 0..<12 {
            let angle = Float(index) / 12 * 2 * .pi + time * 2
            part.add(.sphere, at: [cos(angle) * 4.3, -0.05, sin(angle) * 4.3],
                     size: [0.55, 0.55, 0.55], color: colors[index % 3], material: .twinkle)
        }
        add(part, moved: .placed(at: position, size: [1, 1, 1], lean: sin(time * 1.7) * 0.07))
    }

    private mutating func add(padRocket rocket: PadRocket, at pad: SIMD3<Float>) {
        guard rocket.isPresent else { return }
        var part = SceneLayout(atmosphere: .none, seed: 0)
        let white: SIMD3<Float> = [0.82, 0.83, 0.86]
        let orange: SIMD3<Float> = [0.75, 0.32, 0.07]
        part.add(.cylinder, at: [0, 2, 0], size: [3, 14, 3], color: orange)
        part.add(.cylinder, at: [0, 16, 0], size: [2.6, 4, 2.6], color: white)
        part.add(.cone, at: [0, 20, 0], size: [2.6, 3.4, 2.6], color: white)
        part.add(.cylinder, at: [0, 23, 0], size: [0.35, 2.4, 0.35], color: white)
        for side in [-2.1, 2.1] as [Float] {
            part.add(.cylinder, at: [side, 2, 0], size: [1.3, 11, 1.3], color: white)
            part.add(.cone, at: [side, 13, 0], size: [1.3, 2, 1.3], color: white)
            part.add(.cone, at: [side, 1, 0], size: [1.7, 1.6, 1.7], color: [0.12, 0.12, 0.14])
        }
        part.add(.cone, at: [0, 0.8, 0], size: [2.4, 2, 2.4], color: [0.12, 0.12, 0.14])
        add(part, moved: .placed(at: pad + rocket.offset, size: [1, 1, 1]))
        if rocket.isRolling {
            // The crawler carrying it out.
            let spot = pad + rocket.offset
            add(.box, at: spot + [0, 0.7, 0], size: [8, 0.8, 5], color: [0.3, 0.3, 0.32])
            for x in [-3, 3] as [Float] {
                add(.box, at: spot + [x, 0.35, 2.6], size: [2.2, 0.7, 0.6],
                    color: [0.08, 0.08, 0.09])
            }
        }
    }
}
