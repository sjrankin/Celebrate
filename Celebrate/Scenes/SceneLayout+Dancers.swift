import simd

extension SceneLayout {
    mutating func add(_ dancer: Dancer, index: Int, time: Float) {
        var part = SceneLayout(atmosphere: .none, seed: 0)
        let coat = dancer.coat
        let skin: SIMD3<Float> = [0.75, 0.5, 0.36]
        let beat = time * 4 + Float(index) * 1.7
        let isMoving = dancer.radius > 0
        for side in [-1, 1] as [Float] {
            let step = isMoving ? sin(beat) * side * 0.5 : 0
            part.bone(from: [0, 1.25, side * 0.22],
                      to: [step, 0.15 + max(0, step) * 0.5, side * 0.25],
                      width: 0.32, color: [0.08, 0.07, 0.14])
        }
        part.add(.sphere, at: [0, 1.85, 0], size: [0.8, 1.4, 0.95], color: coat)
        part.head(at: [0, 2.8, 0], hair: [0.04, 0.025, 0.02])
        if let hat = dancer.hat {
            part.add(.cylinder, at: [0, 3.05, 0], size: [0.7, 0.5, 0.7], color: hat)
            part.add(.cylinder, at: [0, 3.05, 0], size: [1.05, 0.09, 1.05], color: hat)
        }
        let raise = (sin(beat * 0.6) + 1) / 2
        for side in [-1, 1] as [Float] {
            var hand: SIMD3<Float> = [0.35, 1.5 + raise * 1.6, side * (0.75 + raise * 0.25)]
            switch dancer.holding {
            case .stein where side > 0: hand = [0.6, 2 + raise * 0.8, 0.4]
            case .stein: hand = [0.2, 1.4, -0.7]
            case .parcel: hand = [0.75, 1.8, side * 0.45]
            case .ribbon where side < 0: hand = [0.2, 1.5, -0.7]
            case .ribbon: hand = [0.35, 2.7, 0.6]
            default: break
            }
            part.bone(from: [0, 2.3, side * 0.45], to: hand, width: 0.25, color: coat)
            part.add(.sphere, at: hand, size: [0.26, 0.26, 0.26], color: skin)
            if dancer.holding == .stein && side > 0 {
                part.add(.cylinder, at: hand + [0.1, -0.15, 0], size: [0.5, 0.65, 0.5],
                         color: [0.9, 0.62, 0.08])
                part.add(.sphere, at: hand + [0.1, 0.55, 0], size: [0.56, 0.34, 0.56],
                         color: [0.95, 0.94, 0.9])
            }
        }
        if dancer.holding == .parcel {
            let wrap: SIMD3<Float> = index % 2 == 0 ? [0.8, 0.05, 0.08] : [0.05, 0.45, 0.2]
            part.add(.box, at: [0.95, 1.95, 0], size: [0.85, 0.75, 1.1], color: wrap)
            part.add(.box, at: [0.95, 1.95, 0], size: [0.9, 0.8, 0.16], color: [0.95, 0.8, 0.2])
        }
        let place = dancer.place(at: time)
        let hop = isMoving ? abs(sin(beat)) * 0.18 : abs(sin(beat * 0.5)) * 0.06
        add(part, moved: .placed(
            at: place.position + [0, hop, 0], size: [1, 1, 1], turn: place.turn
        ))
    }
}
