import simd

extension MovingContent {
    /// Adds the ghosts where they have drifted to.
    mutating func addGhosts(_ homes: [SIMD3<Float>], time: Float) {
        guard !homes.isEmpty else { return }
        let pale: SIMD4<Float> = [0.17, 0.25, 0.29, 1]
        let hollow: SIMD4<Float> = [0.004, 0.006, 0.008, 1]
        var bodies: [MeshInstance] = []
        var heads: [MeshInstance] = []

        func part(
            _ position: SIMD3<Float>, _ size: SIMD3<Float>, _ color: SIMD4<Float>,
            lean: Float = 0
        ) -> MeshInstance {
            MeshInstance(
                model: .placed(at: position, size: size, lean: lean),
                color: color, options: .zero
            )
        }

        for (index, home) in homes.enumerated() {
            let phase = Float(index) * 1.9
            let pace = 0.17 + Float(index) * 0.04
            let spot = home + [
                sin(time * pace + phase) * 6, sin(time * 1.1 + phase) * 0.6,
                cos(time * pace * 0.8 + phase) * 2.5,
            ]
            let sway = sin(time * 1.4 + phase) * 0.14
            bodies.append(part(spot + [0, -1.4, 0], [2.1, 3.1, 1.7], pale, lean: sway))
            heads.append(part(spot + [0, 1.1, 0], [1.5, 1.6, 1.4], pale))
            for side in [-0.28, 0.28] as [Float] {
                heads.append(part(spot + [side, 1.2, 0.68], [0.26, 0.38, 0.2], hollow))
            }
            heads.append(part(spot + [0, 0.65, 0.68], [0.28, 0.5, 0.2], hollow))
        }
        spectres += [(.cone, bodies), (.sphere, heads)]
    }
}

extension SceneLayout {
    /// Adds the dark red eyes at the cabin window, shut now and then.
    mutating func addWatcher(at spot: SIMD3<Float>, time: Float) {
        // A slow blink every seven seconds, and a quick second one every other time.
        let into = time.truncatingRemainder(dividingBy: 14)
        let isShut = (6.0...6.25).contains(into) || (13.0...13.2).contains(into)
            || (13.4...13.55).contains(into)
        guard !isShut else { return }
        for side in [-0.24, 0.24] as [Float] {
            add(.sphere, at: spot + [side, 0, 0], size: [0.32, 0.2, 0.12],
                color: [0.42, 0.0, 0.0], material: .glow)
        }
    }

    /// Adds whichever eyes are open.
    mutating func addEyes(_ eyes: [SIMD3<Float>], time: Float) {
        for (index, spot) in eyes.enumerated() {
            // Each pair stares, blinks, and now and then goes away for a while.
            let cycle = 5 + Float(index % 4) * 1.7
            let into = (time + Float(index) * 2.3).truncatingRemainder(dividingBy: cycle)
            guard into > 0.18 && into < cycle * 0.75 else { continue }
            let color: SIMD3<Float> = index % 3 == 0 ? [1.5, 0.15, 0.05] : [1.3, 1.0, 0.1]
            for side in [-0.24, 0.24] as [Float] {
                add(.sphere, at: spot + [side, 0, 0], size: [0.24, 0.17, 0.15], color: color,
                    material: .glow)
            }
        }
    }
}
