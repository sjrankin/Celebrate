import simd

extension SceneLayout {
    /// A tall, shaggy walker with long swinging arms. It faces +x.
    mutating func add(_ cryptid: Cryptid, walking walk: SaucerVisit.Cow) {
        var part = SceneLayout(atmosphere: .none, seed: 0)
        let isYeti = cryptid.species == .yeti
        let fur: SIMD3<Float> = isYeti ? [0.8, 0.84, 0.92] : [0.3, 0.16, 0.07]
        let skin: SIMD3<Float> = isYeti ? [0.25, 0.36, 0.5] : [0.12, 0.07, 0.045]

        // Bigfoot earns the name.
        let foot: SIMD3<Float> = isYeti ? [1.6, 0.6, 1] : [2.9, 0.75, 1.45]

        /// A limb swinging from `joint`.
        func limb(from joint: SIMD3<Float>, length: Float, width: Float, angle: Float,
                  end: SIMD3<Float>, color: SIMD3<Float>, reach: Float = 0) {
            let along = SIMD3<Float>(sin(angle), -cos(angle), 0)
            part.add(.sphere, at: joint + along * (length / 2), size: [width, length, width],
                     color: color, lean: angle)
            // A foot reaches forward from its ankle.
            part.add(.sphere, at: joint + along * length + [reach, 0, 0], size: end, color: skin)
        }

        let swing = walk.stride * 0.55
        for side in [-1, 1] as [Float] {
            limb(from: [0, 3.6, side * 0.65], length: 3.4, width: 1.1, angle: swing * side,
                 end: foot, color: fur, reach: isYeti ? 0 : foot.x / 2 - 0.45)
            limb(from: [0.3, 6, side * 1.4], length: 3.6, width: 0.85,
                 angle: -swing * side * 0.9, end: [0.7, 0.8, 0.6], color: fur)
        }
        part.add(.sphere, at: [0, 4.9, 0], size: [2.4, 3.6, 2.7], color: fur)
        // Heavy shoulders, hunched a little forward.
        part.add(.sphere, at: [0.2, 5.9, 0], size: [2.3, 1.9, 3.2], color: fur)
        part.add(.sphere, at: [0.65, 7.25, 0], size: [1.7, 1.9, 1.6], color: fur)
        part.add(.sphere, at: [1.3, 7.1, 0], size: [0.65, 1.15, 1.15], color: skin)
        for side in [-0.28, 0.28] as [Float] {
            part.add(.sphere, at: [1.63, 7.35, side], size: [0.16, 0.17, 0.2],
                     color: isYeti ? [0.3, 0.8, 1.0] : [0.9, 0.55, 0.15], material: .glow)
        }
        add(part, moved: .placed(at: walk.position, size: [1, 1, 1], turn: walk.turn))
    }
}
