import simd

extension SceneLayout {
    /// Adds the ghosts where they have drifted to, and whichever eyes are open.
    mutating func addHaunts(ghosts: [SIMD3<Float>], eyes: [SIMD3<Float>], time: Float) {
        let pale: SIMD3<Float> = [0.3, 0.42, 0.46]
        let hollow: SIMD3<Float> = [0.005, 0.008, 0.01]
        for (index, home) in ghosts.enumerated() {
            let phase = Float(index) * 1.9
            let pace = 0.17 + Float(index) * 0.04
            let spot = home + [
                sin(time * pace + phase) * 6, sin(time * 1.1 + phase) * 0.6,
                cos(time * pace * 0.8 + phase) * 2.5,
            ]
            let sway = sin(time * 1.4 + phase) * 0.14
            add(.sphere, at: spot + [0, 1.1, 0], size: [1.5, 1.6, 1.4], color: pale,
                material: .glow)
            add(.cone, at: spot + [0, -1.4, 0], size: [2.1, 3.1, 1.7], color: pale, lean: sway,
                material: .glow)
            for side in [-0.28, 0.28] as [Float] {
                add(.sphere, at: spot + [side, 1.2, 0.68], size: [0.26, 0.38, 0.2], color: hollow)
            }
            add(.sphere, at: spot + [0, 0.65, 0.68], size: [0.28, 0.5, 0.2], color: hollow)
        }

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
