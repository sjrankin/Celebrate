import simd

/// Larger things that move at a festival.
extension SceneLayout {
    /// A long dragon winding round a ring in front of `center`, rising and falling.
    mutating func addDragon(around center: SIMD3<Float>, time: Float) {
        let red: SIMD3<Float> = [0.85, 0.03, 0.02]
        let gold: SIMD3<Float> = [1.0, 0.7, 0.05]
        func point(_ along: Float) -> SIMD3<Float> {
            let angle = along * 0.42
            return center + [cos(angle) * 15, 3 + sin(along * 2.2) * 1.1, sin(angle) * 5]
        }
        let clock = time * 1.3
        for index in 0..<34 {
            let along = clock - Float(index) * 0.17
            let spot = point(along)
            let width = 1.9 - Float(index) * 0.035
            add(.sphere, at: spot, size: [width, width, width], color: red)
            add(.cone, at: spot + [0, width * 0.38, 0], size: [0.5, 0.8, 0.5], color: gold)
            // Carried on poles.
            if index % 6 == 2 {
                add(.cylinder, at: [spot.x, 0, spot.z], size: [0.14, spot.y, 0.14],
                    color: [0.25, 0.15, 0.08])
            }
        }
        let head = point(clock + 0.25)
        let ahead = point(clock + 0.45) - head
        var part = SceneLayout(atmosphere: .none, seed: 0)
        part.add(.sphere, at: [0, 0, 0], size: [3, 2.4, 2.6], color: red)
        part.add(.sphere, at: [1.4, -0.3, 0], size: [2, 1.1, 1.8], color: gold)
        part.add(.sphere, at: [1.2, -1, 0], size: [1.8, 0.5, 1.5], color: red)
        for side in [-0.75, 0.75] as [Float] {
            part.add(.sphere, at: [1.1, 0.7, side], size: [0.6, 0.6, 0.6], color: [1, 1, 0.9],
                     material: .glow)
            part.add(.sphere, at: [1.4, 0.72, side], size: [0.24, 0.24, 0.24],
                     color: [0.01, 0.0, 0.0])
            part.add(.cone, at: [-0.2, 0.9, side], size: [0.45, 1.8, 0.45], color: gold,
                     lean: 0.6)
        }
        add(part, moved: .placed(at: head, size: [1, 1, 1], turn: atan2(-ahead.z, ahead.x)))
    }

    /// A slowly turning big wheel with hanging cars, on an A-shaped stand.
    mutating func addBigWheel(at hub: SIMD3<Float>, time: Float) {
        let steel: SIMD3<Float> = [0.6, 0.62, 0.7]
        let cars: [SIMD3<Float>] = [[0.9, 0.08, 0.08], [0.1, 0.35, 0.9], [1.0, 0.75, 0.05]]
        for side in [-4.5, 4.5] as [Float] {
            strut(from: [hub.x + side, 0, hub.z - 0.8], to: hub - [0, 0, 0.8], width: 0.4,
                  color: steel)
        }
        let radius: Float = 8
        let count = 12
        func point(_ index: Int) -> SIMD3<Float> {
            let angle = Float(index) / Float(count) * 2 * .pi + time * 0.18
            return hub + [cos(angle) * radius, sin(angle) * radius, 0]
        }
        for index in 0..<count {
            let spot = point(index)
            strut(from: hub, to: spot, width: 0.12, color: steel)
            strut(from: spot, to: point(index + 1), width: 0.2, color: steel)
            add(.rounded, at: spot - [0, 0.8, -0.3], size: [1.5, 1.3, 1.2],
                color: cars[index % cars.count])
            add(.sphere, at: spot + [0, 0, 0.3], size: [0.35, 0.35, 0.35],
                color: cars[(index + 1) % cars.count], material: .twinkle)
        }
    }

    /// Ribbons from the top of a maypole to the hands of those dancing round it.
    mutating func addRibbons(from top: SIMD3<Float>, to dancers: [Dancer], time: Float) {
        for dancer in dancers where dancer.holding == .ribbon {
            let place = dancer.place(at: time)
            let placed = float4x4.placed(at: place.position, size: [1, 1, 1], turn: place.turn)
            let hand = placed * SIMD4(0.35, 2.7, 0.6, 1)
            strut(from: top, to: [hand.x, hand.y, hand.z], width: 0.16, color: dancer.coat)
        }
    }
}
