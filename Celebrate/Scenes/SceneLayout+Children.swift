import simd

extension SceneLayout {
    static let childCount = 8

    /// Where a child has run to, and which way they face. Two bands of three chase round
    /// rings in the open grass, and a pair bat a paper balloon to and fro.
    static func child(_ index: Int, time: Float) -> (position: SIMD3<Float>, turn: Float) {
        if index >= 6 {
            // Facing each other, skipping a little from side to side.
            let side: Float = index == 6 ? -1 : 1
            let sway = sin(time * 1.6 + Float(index)) * 0.6
            return ([14 + side * 2.2, 0, 10 + sway], side < 0 ? 0 : .pi)
        }
        let isFirst = index < 3
        let center: SIMD2<Float> = isFirst ? [3.5, -3.5] : [-12, 13]
        let radius: SIMD2<Float> = isFirst ? [4.5, 3] : [3.2, 2.8]
        let way: Float = isFirst ? 1 : -1
        // Spurts and pauses, each on their own beat, without ever passing the one ahead.
        let angle = way * (time * 1.1 + Float(index % 3) * 2.1
            + sin(time * 1.7 + Float(index) * 2) * 0.3)
        let position = center + SIMD2(cos(angle), sin(angle)) * radius
        let heading = SIMD2(-sin(angle), cos(angle)) * radius * way
        return ([position.x, 0, position.y], atan2(-heading.y, heading.x))
    }

    mutating func addChildren(time: Float) {
        let coats: [SIMD3<Float>] = [
            [1.0, 0.75, 0.05], [0.1, 0.6, 0.9], [0.95, 0.2, 0.15], [0.3, 0.8, 0.25],
            [0.95, 0.4, 0.65], [0.55, 0.25, 0.8], [1.0, 0.45, 0.05], [0.1, 0.75, 0.65],
        ]
        for index in 0..<Self.childCount {
            var part = SceneLayout(atmosphere: .none, seed: 0)
            let coat = coats[index % coats.count]
            let isRunning = index < 6
            let stride = sin(time * (isRunning ? 11 : 5) + Float(index) * 1.9)
            let hop = abs(stride) * (isRunning ? 0.25 : 0.12)
            for side in [-1, 1] as [Float] {
                let swing = isRunning ? stride * side : stride * side * 0.25
                part.bone(from: [0, 1, side * 0.22],
                          to: [swing * 0.65, 0.15 + max(0, swing) * 0.3, side * 0.24],
                          width: 0.3, color: [0.1, 0.1, 0.2])
                // Arms flung wide in the chase, or reaching up for the balloon.
                let hand: SIMD3<Float> = isRunning
                    ? [-swing * 0.6, 1.75, side * 1.1]
                    : [0.65, 2.1 + max(0, stride) * 0.6, side * 0.5]
                part.bone(from: [0, 1.85, side * 0.4], to: hand, width: 0.24, color: coat)
            }
            part.add(.sphere, at: [0, 1.5, 0], size: [0.75, 1.1, 0.85], color: coat)
            // Big heads on small bodies.
            part.head(at: [0, 2.4, 0], hair: [0.03, 0.02, 0.02])
            let place = Self.child(index, time: time)
            add(part, moved: .placed(
                at: place.position + [0, hop, 0], size: [0.85, 0.85, 0.85], turn: place.turn
            ))
        }
        // The paper balloon, arcing from one to the other.
        let flight = time * 0.7
        let across = sin(flight * .pi / 2)
        add(.sphere, at: [14 + across * 1.7, 2.4 + abs(cos(flight * .pi / 2)) * 2.2, 10],
            size: [0.8, 0.8, 0.8], color: [0.95, 0.15, 0.1])
        add(.sphere, at: [14 + across * 1.7, 2.4 + abs(cos(flight * .pi / 2)) * 2.2, 10],
            size: [0.82, 0.25, 0.82], color: [0.95, 0.9, 0.85])
    }
}
