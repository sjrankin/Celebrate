import simd

extension SceneLayout {
    /// Balloons, the rocket, the saucer, and the cows as they are at this moment.
    func moving(
        seed: UInt64, time: Float, timing: EventTiming = .normal, aspect: Float = 16 / 9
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
        for (index, home) in cattle.enumerated() {
            solids.add(cow: .grazing(around: home, index: index, seed: seed, time: time))
        }
        for (index, home) in horses.enumerated() {
            // Numbered apart from the cows, so that their wanderings differ.
            solids.add(horse: .grazing(
                around: home, index: index + cattle.count, seed: seed, time: time
            ), coat: index)
        }
        for (index, animal) in animals.enumerated() {
            solids.add(animal, index: index + cattle.count + horses.count, seed: seed,
                       time: time, drifts: drifts)
        }
        if hasTraffic {
            solids.addSignals(time: time)
            let traffic = Vehicle.traffic(seed: seed, time: time, timing: timing)
            for vehicle in Vehicle.parked + traffic {
                solids.add(vehicle, time: time)
                if vehicle.isPolice {
                    let isRed = Int(time * 5) % 2 == 0
                    content.lights.append(PointLight(
                        at: vehicle.position + [0, 2.6, 0],
                        color: isRed ? [1.6, 0.05, 0.02] : [0.05, 0.25, 1.8], reach: 5
                    ))
                }
            }
        }
        for (index, picnicker) in picnickers.enumerated() {
            solids.add(picnicker, index: index, time: time)
        }
        if hasPlayingChildren { solids.addChildren(time: time) }
        if hasParade {
            solids.addMarchers(time: time)
            content.addParadeSparks(time: time)
        }
        if let windmillHub { solids.addWheel(at: windmillHub, time: time) }
        if let sparkler {
            content.addSparks(
                at: sparkler, time: time, colors: [[4, 2.8, 1], [4, 4, 3.4]], size: 1.8,
                seed: 5
            )
            content.lights.append(PointLight(
                at: sparkler + [0, 0, 1], color: [1.4, 1, 0.45], reach: 4
            ))
        }
        if atmosphere.showsMoonAndStars, let star = ShootingStar.current(
            seed: seed, time: time, timing: timing, aspect: aspect
        ) {
            content.add(star)
        }
        for (index, bird) in birds.enumerated() {
            guard let pose = bird.pose(index: index, seed: seed, time: time) else { continue }
            solids.add(bird, pose: pose, index: index, time: time)
        }
        for (index, dancer) in dancers.enumerated() {
            solids.add(dancer, index: index, time: time)
        }
        if let dragon { solids.addDragon(around: dragon, time: time) }
        if let bigWheel { solids.addBigWheel(at: bigWheel, time: time) }
        if let maypole { solids.addRibbons(from: maypole, to: dancers, time: time) }
        content.addPowder(around: powderSpots, time: time)
        content.addSmoke(from: incense, time: time)
        content.addFloatingLanterns(floatingLanterns, time: time, into: &solids)
        if let cryptid, let walk = cryptid.walk(seed: seed, time: time, timing: timing) {
            solids.add(cryptid, walking: walk)
            // A little moonlight falls on it, so that it can be made out among the trees.
            content.lights.append(PointLight(
                at: walk.position + [0, 7, 5], color: [0.6, 0.65, 0.8], reach: 5
            ))
        }
        // A tall, narrow view has no room beside the city for the lighthouse.
        if let lighthouse, aspect >= 1 {
            solids.addLighthouse(at: lighthouse)
            content.addBeam(from: lighthouse + Self.lampOffset, time: time)
            if let keeper = LighthouseKeeper.state(time: time, timing: timing) {
                content.add(keeper, at: lighthouse, time: time, into: &solids)
            }
        }
        if let mast { content.addBroadcast(from: mast, time: time) }
        if dropsEggs {
            let eggs = EasterEgg.all(
                seed: seed, time: time, timing: timing, rabbits: animals,
                firstIndex: cattle.count + horses.count
            )
            for egg in eggs { solids.add(egg, time: time) }
        }
        for heart in spinningHearts {
            solids.add(.heart, at: heart.center, size: SIMD3(repeating: heart.width),
                       color: heart.color, turn: time * 0.45, material: .metal)
        }
        if let watcher { solids.addWatcher(at: watcher, time: time) }
        content.sprites.appendPetals(from: petalSources, time: time)
        solids.addEyes(eyes, time: time)
        content.addGhosts(ghosts, time: time)
        content.instances = solids.instances
        return content
    }

    /// Copies another layout's solids in, moved as one piece.
    mutating func add(_ part: SceneLayout, moved transform: float4x4) {
        for (kind, solids) in part.instances {
            instances[kind, default: []] += solids.map { solid in
                var copy = solid
                copy.model = transform * solid.model
                return copy
            }
        }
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
