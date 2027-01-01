import simd

extension SceneLayout {
    mutating func add(_ picnicker: Picnicker, index: Int, time: Float) {
        var part = SceneLayout(atmosphere: .none, seed: 0)
        let coat = picnicker.coat
        let legs: SIMD3<Float> = [0.07, 0.07, 0.12]
        let skin: SIMD3<Float> = [0.85, 0.6, 0.45]
        // Each keeps their own time.
        let phase = time * 1.3 + Float(index) * 2.4

        for side in [-0.3, 0.3] as [Float] {
            part.bone(from: [0, 0.35, side], to: [1.15, 0.35, side], width: 0.45, color: legs)
        }
        part.add(.sphere, at: [0, 1.05, 0], size: [0.85, 1.6, 1.05], color: coat)
        let raise = pow(max(0, sin(phase)), 2)
        let isGazing = picnicker.activity == .gazing
        // A drinker tips their head back to empty the cup.
        let gaze = switch picnicker.activity {
        case .eating: Float(0)
        case .drinking: raise * 0.4
        case .gazing: 0.4 + sin(phase * 0.4) * 0.12
        }
        part.head(at: [0.05, 2.15, 0],
                  hair: index % 3 == 2 ? [0.2, 0.09, 0.03] : [0.025, 0.02, 0.025], gaze: gaze)
        for side in [-1, 1] as [Float] {
            let shoulder = SIMD3<Float>(0.05, 1.5, side * 0.52)
            var hand = SIMD3<Float>(0.75, 0.7, side * 0.4)
            if !isGazing && side > 0 {
                hand = simd_mix(hand, [0.65, 1.9, 0.15], SIMD3(repeating: raise))
            } else if isGazing {
                // Leaning back on the hands.
                hand = [-0.6, 0.25, side * 0.6]
            }
            let elbow = (shoulder + hand) / 2 - [0.15, 0.25, 0]
            part.bone(from: shoulder, to: elbow, width: 0.3, color: coat)
            part.bone(from: elbow, to: hand, width: 0.26, color: coat)
            part.add(.sphere, at: hand, size: [0.25, 0.25, 0.25], color: skin)
            if picnicker.activity == .drinking && side > 0 {
                // A shallow red cup.
                part.add(.cylinder, at: hand + [0.15, 0, 0], size: [0.28, 0.18, 0.28],
                         color: [0.8, 0.04, 0.03])
                part.add(.cylinder, at: hand + [0.15, 0.18, 0], size: [0.48, 0.1, 0.48],
                         color: [0.9, 0.1, 0.06])
            } else if picnicker.activity == .eating && side > 0 {
                // A triangle of rice in its strip of seaweed.
                part.add(.cone, at: hand + [0.1, 0, 0], size: [0.55, 0.55, 0.55],
                         color: [0.92, 0.92, 0.88])
                part.add(.box, at: hand + [0.25, 0.12, 0], size: [0.22, 0.24, 0.24],
                         color: [0.02, 0.07, 0.03])
            }
        }
        add(part, moved: .placed(at: picnicker.position, size: [1, 1, 1], turn: picnicker.turn))
    }
}
