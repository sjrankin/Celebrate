import simd

extension SceneLayout {
    /// Adds a bird as it is now, its head along +x.
    mutating func add(_ bird: Bird, pose: Bird.Pose, index: Int, time: Float) {
        var part = SceneLayout(atmosphere: .none, seed: 0)
        let isOwl = bird.kind == .owl
        let color = bird.color
        let dark = color * 0.55
        let beak: SIMD3<Float> = [1.0, 0.6, 0.05]
        if isOwl {
            part.add(.sphere, at: [0, 0.75, 0], size: [1.05, 1.5, 1.1], color: color)
            part.add(.sphere, at: [0.08, 1.7, 0], size: [1, 0.95, 1.15], color: color)
            part.add(.sphere, at: [0.25, 0.7, 0], size: [0.75, 1.1, 0.8], color: color * 1.7)
            // Great staring eyes, which blink now and then.
            let isBlinking = (time + Float(index) * 1.7).truncatingRemainder(dividingBy: 5) < 0.18
            for side in [-0.27, 0.27] as [Float] {
                part.add(.sphere, at: [0.5, 1.78, side],
                         size: [0.2, isBlinking ? 0.06 : 0.4, 0.4],
                         color: [1.0, 0.75, 0.05], material: .glow)
                if !isBlinking {
                    part.add(.sphere, at: [0.61, 1.78, side], size: [0.06, 0.18, 0.18],
                             color: [0.01, 0.005, 0.0])
                }
                part.add(.cone, at: [0.05, 2.0, side * 1.5], size: [0.26, 0.5, 0.26], color: dark)
            }
            part.add(.cone, at: [0.58, 1.65, 0], size: [0.18, 0.3, 0.18], color: beak,
                     lean: .pi * 0.85)
        } else {
            // Pecking tips the head and breast down.
            let dip: Float = pose.isPecking ? 0.35 : 0
            part.add(.sphere, at: [0, 0.55, 0], size: [1.15, 0.72, 0.68], color: color,
                     lean: -dip)
            part.add(.sphere, at: [0.55, 0.95 - dip, 0], size: [0.55, 0.52, 0.5], color: color)
            part.add(.cone, at: [0.78, 0.94 - dip * 1.2, 0], size: [0.18, 0.34, 0.18],
                     color: beak, lean: -.pi / 2 - dip)
            part.add(.sphere, at: [-0.72, 0.64, 0], size: [0.8, 0.14, 0.34], color: dark,
                     lean: -0.35)
            for side in [-0.2, 0.2] as [Float] {
                part.add(.sphere, at: [0.74, 1.03 - dip, side], size: [0.09, 0.09, 0.09],
                         color: [0.01, 0.01, 0.01])
                if !pose.isFlying {
                    part.add(.cylinder, at: [0.05, 0, side * 0.7], size: [0.08, 0.35, 0.08],
                             color: beak * 0.5)
                }
            }
        }
        let shoulder: Float = isOwl ? 1.15 : 0.7
        for side in [-1, 1] as [Float] {
            if pose.isFlying {
                // Turned a quarter, so that leaning raises and lowers the tip.
                let span: Float = isOwl ? 1.5 : 1.1
                part.add(.sphere,
                         at: [0, shoulder + sin(pose.flap) * span / 2,
                              side * (0.25 + cos(pose.flap) * span / 2)],
                         size: [span, 0.1, isOwl ? 0.75 : 0.5], color: dark, turn: .pi / 2,
                         lean: -side * pose.flap)
            } else {
                part.add(.sphere, at: [-0.1, shoulder - (isOwl ? 0.4 : 0.1),
                    side * (isOwl ? 0.5 : 0.3)],
                         size: [0.75, isOwl ? 1 : 0.42, 0.2], color: dark)
            }
        }
        let size: Float = isOwl ? 1.35 : 1.15
        add(part, moved: .placed(at: pose.position, size: SIMD3(repeating: size), turn: pose.turn))
    }
}
