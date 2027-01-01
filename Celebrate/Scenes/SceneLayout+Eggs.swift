import simd

extension SceneLayout {
    /// A painted egg, falling the short way from its rabbit and then lying there.
    mutating func add(_ egg: EasterEgg, time: Float) {
        let fall = max(0, 1 - (time - egg.dropped) / 0.4)
        let spot = egg.position + [0, 0.6 + fall * 0.9, 0]
        add(.sphere, at: spot, size: [0.95, 1.3, 0.95], color: egg.color)
        add(.sphere, at: spot, size: [0.98, 0.24, 0.98], color: [0.97, 0.96, 0.9])
    }
}
