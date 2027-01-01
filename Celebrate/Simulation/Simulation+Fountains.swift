import simd

extension Simulation {
    /// Sets out a row of fountains, with pinwheels among them, about once a minute while
    /// fireworks are automatic. At a wedding they keep to the sides, clear of the aisle and
    /// the arch.
    mutating func lightFountains() {
        guard automatic, step >= nextFountains else { return }
        nextFountains = step + Int(random.float(54...66)) * Show.stepsPerSecond
        let row: [Float] = switch scene {
        case .wedding: [-30, -22, 22, 30]
        // None in front of the cake's greeting.
        case .birthday: [-18, 18]
        default: [-16, 0, 16]
        }
        for x in row {
            fountains.append(Fountain(
                position: [x + random.float(-3...3), 0.3, random.float(3...7)],
                color: randomColor()
            ))
        }
        setOutPinwheels()
    }

    private mutating func setOutPinwheels() {
        let row: [Float] = scene == .wedding ? [-26, 26] : [-8, 8]
        for x in row {
            pinwheels.append(Pinwheel(
                position: [x + random.float(-1.5...1.5), 3.2, random.float(4...7)],
                color: randomColor()
            ))
        }
    }

    mutating func movePinwheels(_ dt: Float) {
        for index in pinwheels.indices {
            pinwheels[index].age += dt
            let strength = pinwheels[index].strength
            // Alternate wheels turn opposite ways.
            let way: Float = pinwheels[index].position.x < 0 ? 1 : -1
            let turn = way * 10 * strength * dt
            pinwheels[index].angle += turn
            let wheel = pinwheels[index]
            guard strength > 0.05 else { continue }
            for arm in 0..<Pinwheel.arms {
                for number in 0..<2 {
                    // Spread along the arc turned in this step, so the trail has no gaps.
                    let angle = wheel.angle - turn * random.float(0...1)
                        + Float(arm) / Float(Pinwheel.arms) * 2 * .pi
                    let out = SIMD3<Float>(cos(angle), sin(angle), 0)
                    let along = SIMD3<Float>(-sin(angle), cos(angle), 0) * -way
                    add(Spark(
                        position: wheel.position + out * Pinwheel.radius,
                        velocity: (along * random.float(7...11) + out * random.float(1...3))
                            * strength + [0, 0, random.float(-0.6...0.6)],
                        color: number == 0 && arm % 2 == 0 ? [1, 0.9, 0.7] : wheel.color * 0.7,
                        life: random.float(0.35...0.75),
                        size: 0.11,
                        gravity: 9,
                        drag: 0.9
                    ))
                }
            }
        }
        pinwheels.removeAll { $0.age >= Fountain.lifetime }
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
