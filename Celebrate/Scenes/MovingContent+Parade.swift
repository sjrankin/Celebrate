import simd

extension MovingContent {
    /// Red, white, and blue sparks from the sparklers in the parade.
    mutating func addParadeSparks(time: Float) {
        for index in SceneLayout.sparklerCarriers {
            let marcher = SceneLayout.marcher(index, time: time)
            let size = SceneLayout.marcherSize
            let placed = float4x4.placed(
                at: marcher.position, size: [size, size, size], turn: marcher.turn
            )
            let tip = placed * SIMD4(SceneLayout.sparklerTip, 1)
            addSparks(
                at: [tip.x, tip.y, tip.z], time: time,
                colors: [[5, 0.15, 0.1], [3.2, 3.2, 3.4], [0.15, 0.5, 6]], size: 1.7,
                seed: UInt64(index) * 1_000_003
            )
        }
    }
}
