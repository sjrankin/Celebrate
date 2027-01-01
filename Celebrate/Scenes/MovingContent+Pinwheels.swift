import simd

extension MovingContent {
    /// The posts and spinning spokes of the pinwheels, and the glow they cast.
    mutating func add(_ pinwheels: [Pinwheel]) {
        var solids = SceneLayout(atmosphere: .none, seed: 0)
        let wood: SIMD3<Float> = [0.2, 0.12, 0.06]
        for wheel in pinwheels {
            let hub = wheel.position
            solids.add(.cylinder, at: [hub.x, 0, hub.z - 0.15], size: [0.22, hub.y, 0.22],
                       color: wood)
            for arm in 0..<Pinwheel.arms / 2 {
                let angle = wheel.angle + Float(arm) / Float(Pinwheel.arms) * 2 * .pi
                solids.add(.box, at: hub, size: [Pinwheel.radius * 2, 0.14, 0.1], color: wood,
                           lean: angle)
            }
            solids.add(.sphere, at: hub, size: [0.5, 0.5, 0.35], color: wheel.color,
                       material: .glow)
            lights.append(PointLight(
                at: hub + [0, 0, 1], color: wheel.color * (1.2 * wheel.strength), reach: 4
            ))
        }
        for (kind, added) in solids.instances {
            instances[kind, default: []] += added
        }
    }
}
