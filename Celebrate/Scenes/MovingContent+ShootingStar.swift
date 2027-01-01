extension MovingContent {
    /// A bright head drawing a tail that thins and fades behind it.
    mutating func add(_ star: ShootingStar) {
        // It flares into view and burns out.
        let glow = min(1, star.age * 6, (ShootingStar.lifetime - star.age) * 2.5)
        let length = min(24, star.age * 60)
        sprites.append(Sprite(at: star.head, radius: 0.75,
                              color: SIMD3<Float>(5, 5, 5.5) * glow))
        let count = 40
        for index in 1...count {
            let back = Float(index) / Float(count)
            sprites.append(Sprite(
                at: star.head - star.direction * (back * length),
                radius: 0.5 * (1 - back * 0.7),
                color: SIMD3<Float>(1.6, 2, 2.8) * (glow * (1 - back) * (1 - back))
            ))
        }
    }
}
