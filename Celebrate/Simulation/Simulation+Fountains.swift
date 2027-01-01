extension Simulation {
    /// Sets out a row of three fountains about once a minute while fireworks are automatic.
    mutating func lightFountains() {
        guard automatic, step >= nextFountains else { return }
        nextFountains = step + Int(random.float(54...66)) * Show.stepsPerSecond
        for x in [-16, 0, 16] as [Float] {
            fountains.append(Fountain(
                position: [x + random.float(-3...3), 0.3, random.float(3...7)],
                color: randomColor()
            ))
        }
    }

    mutating func moveFountains(_ dt: Float) {
        for index in fountains.indices {
            fountains[index].age += dt
            let fountain = fountains[index]
            let strength = fountain.strength
            for number in 0..<Int(3 * strength) {
                add(Spark(
                    position: fountain.position,
                    velocity: [random.float(-3...3),
                               random.float(12...20) * (0.5 + strength / 2),
                               random.float(-3...3)],
                    // A few white sparks among the colored ones.
                    color: number == 0 ? [1, 0.95, 0.85] : fountain.color * 0.6,
                    life: random.float(0.9...1.5),
                    size: 0.13,
                    gravity: 11,
                    drag: 0.7
                ))
            }
        }
        fountains.removeAll { $0.age >= Fountain.lifetime }
    }
}
