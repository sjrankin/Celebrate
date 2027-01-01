import simd

extension MovingContent {
    /// The keeper, their open door, and the sparks, beside a lighthouse standing at `base`.
    mutating func add(
        _ keeper: LighthouseKeeper, at base: SIMD3<Float>, time: Float,
        into solids: inout SceneLayout
    ) {
        // Lamplight from the open doorway.
        solids.add(.box, at: base + [0, 2.3, 1.68], size: [0.95, 2.2, 0.08],
                   color: [0.9, 0.6, 0.22], material: .glow)

        let door = base + [0, 1.15, 1.9]
        let spot = base + [0.5, 0.8, 2.9]
        let stride = keeper.isWaving ? 0 : sin(time * 9)
        var part = SceneLayout(atmosphere: .none, seed: 0)
        let coat: SIMD3<Float> = [0.95, 0.7, 0.05]
        for side in [-1, 1] as [Float] {
            part.bone(from: [0, 1.2, side * 0.22], to: [stride * side * 0.5, 0.15, side * 0.24],
                      width: 0.32, color: [0.05, 0.07, 0.16])
        }
        part.add(.sphere, at: [0, 1.8, 0], size: [0.85, 1.4, 0.95], color: coat)
        part.head(at: [0, 2.75, 0], hair: [0.25, 0.12, 0.04])
        // One arm hangs or swings; the other holds the sparkler up and waves it.
        part.bone(from: [0, 2.2, -0.45], to: [-stride * 0.4, 1.25, -0.65], width: 0.26,
                  color: coat)
        let sweep = keeper.isWaving ? sin(time * 5) : 0
        // The figure's side axis is across the viewer's sight, so the wave goes along it.
        let hand: SIMD3<Float> = keeper.isWaving
            ? [0.35, 3.05 - abs(sweep) * 0.35, 0.85 + sweep * 0.55] : [0.25, 1.35, 0.65]
        let tip: SIMD3<Float> = hand + (keeper.isWaving ? [0.1, 0.75, sweep * 0.45] : [0, 0, 0])
        part.add(.sphere, at: (SIMD3<Float>(0, 2.2, 0.45) + hand) / 2,
                 size: [0.28, 0.28, 0.28], color: coat)
        part.bone(from: [0, 2.2, 0.45], to: [hand.x, hand.y, (0.45 + hand.z) / 2], width: 0.25,
                  color: coat)
        part.add(.sphere, at: hand, size: [0.28, 0.28, 0.28], color: [0.85, 0.6, 0.45])

        let position = door + (spot - door) * keeper.out
        // Facing the viewer, or the door on the way back.
        let turn: Float = keeper.isReturning ? .pi / 2 : -.pi / 2
        let placed = float4x4.placed(
            at: position, size: [0.75, 0.75, 0.75], turn: turn
        )
        solids.add(part, moved: placed)
        guard keeper.isWaving else { return }

        func world(_ point: SIMD3<Float>) -> SIMD3<Float> {
            let moved = placed * SIMD4(point, 1)
            return [moved.x, moved.y, moved.z]
        }
        let from = world(hand)
        let end = world(tip)
        // The wire, as short beads from the hand to the burning end.
        for step in 1...5 {
            solids.add(.sphere, at: from + (end - from) * (Float(step) / 6),
                       size: [0.09, 0.09, 0.09], color: [0.5, 0.45, 0.4])
        }
        addSparks(at: end, time: time, colors: [[4, 2.6, 0.9]], size: 1, seed: 77)
        lights.append(PointLight(at: end + [0, 0, 0.6], color: [1.6, 1.1, 0.4], reach: 3))
    }
}
