import Foundation
import simd

extension Simulation {
    private static let palette: [SIMD3<Float>] = [
        [1.0, 0.25, 0.2], [1.0, 0.65, 0.15], [1.0, 0.9, 0.4], [0.3, 1.0, 0.4],
        [0.25, 0.7, 1.0], [0.55, 0.35, 1.0], [1.0, 0.35, 0.75], [0.9, 0.95, 1.0],
    ]

    mutating func randomColor() -> SIMD3<Float> {
        Self.palette.randomElement(using: &random) ?? [1, 1, 1]
    }

    /// Each launch takes the next recording, so no two in a row are alike. About one in
    /// twenty squeals on the way up.
    mutating func addLaunchSound(x: Float, volume: Float) {
        // Drawn apart from the show's random numbers, which are left alone.
        var chance = SeededGenerator(seed: seed &+ UInt64(launchCount) &* 104_729)
        let squeals = chance.next() % 20 == 0
        cues.append(SoundCue(
            squeals ? .squeal : .launch, x: x, volume: volume, variant: launchCount
        ))
        launchCount += 1
    }

    mutating func launch(style: FireworkStyle, x: Float, z: Float) {
        // Rockets use the sky that is in view, leaving room above for the burst.
        let ceiling = min(90, max(40, camera.topOfView(aspect: viewAspect) - 11))
        let height = random.float((ceiling * 0.58)...ceiling)
        let fuse = random.float(1.2...1.6)
        addLaunchSound(x: x, volume: 0.6)
        rockets.append(Rocket(
            position: [x, 0.5, z],
            velocity: [random.float(-1.5...1.5), height / fuse, random.float(-1...1)],
            color: randomColor(),
            style: style,
            fuse: fuse
        ))
    }

    mutating func moveRockets(_ dt: Float) {
        var burst: [Rocket] = []
        for index in rockets.indices {
            rockets[index].fuse -= dt
            rockets[index].position += rockets[index].velocity * dt
            let rocket = rockets[index]
            for _ in 0..<3 {
                add(Spark(
                    position: rocket.position,
                    velocity: random.direction() * 0.8,
                    color: [1.0, 0.7, 0.35],
                    life: random.float(0.25...0.6),
                    size: 0.12
                ))
            }
            if rocket.fuse <= 0 { burst.append(rocket) }
        }
        rockets.removeAll { $0.fuse <= 0 }
        for rocket in burst {
            if let message = rocket.message {
                scatter(message, from: rocket)
            } else {
                explode(rocket)
            }
        }
    }

    private mutating func explode(_ rocket: Rocket) {
        flashes.append(Flash(position: rocket.position, color: rocket.color, intensity: 1))
        cues.append(SoundCue(.burst, x: rocket.position.x))
        if rocket.style == .crackle {
            cues.append(SoundCue(.crackle, x: rocket.position.x))
        }
        let second = randomColor()
        let count: Int = switch rocket.style {
        case .peony: 650
        case .willow: 450
        case .ring: 220
        case .crackle: 400
        case .palm: 14
        case .serpent: 90
        }
        // A ring can face any way: full circles, ellipses, and slivers seen nearly edge-on.
        let axis = random.direction()
        let helper: SIMD3<Float> = abs(axis.y) < 0.9 ? [0, 1, 0] : [1, 0, 0]
        let across = simd_normalize(simd_cross(axis, helper))
        let along = simd_cross(axis, across)
        for index in 0..<count {
            var direction = random.direction()
            var speed = random.float(11...14)
            var spark = Spark(
                position: rocket.position, velocity: .zero, color: rocket.color,
                life: random.float(1.3...2.0), size: 0.2
            )
            switch rocket.style {
            case .peony:
                if index.isMultiple(of: 3) {
                    spark.color = second
                    speed *= 0.55
                }
            case .willow:
                spark.color = [1.0, 0.72, 0.3]
                spark.life = random.float(2.6...3.8)
                spark.drag = 1.5
                spark.gravity = 4
                speed *= 0.85
            case .ring:
                let angle = Float(index) / Float(count) * 2 * .pi
                direction = across * cos(angle) + along * sin(angle)
                speed = 13
                spark.size = 0.28
            case .crackle:
                speed *= random.float(0.5...1)
                spark.crackles = true
                spark.life = random.float(0.8...1.5)
            case .palm:
                direction = simd_normalize(SIMD3<Float>(direction.x, abs(direction.y), direction.z))
                spark.size = 0.6
                spark.drag = 0.7
                spark.life = 1.8
                speed = random.float(9...13)
            case .serpent:
                if index.isMultiple(of: 2) { spark.color = second }
                // Swings at right angles to the way out, so the path still leads from the center.
                let aside = simd_cross(direction, random.direction())
                spark.swerve = simd_normalize(aside) * random.float(6...10)
                spark.swerveRate = random.float(6...12)
                spark.life = random.float(1.6...2.2)
                spark.gravity = 3
                spark.size = 0.3
                speed = random.float(15...19)
            }
            spark.velocity = direction * speed
            add(spark)
        }
    }

    mutating func moveSparks(_ dt: Float) {
        var children: [Spark] = []
        var live = 0
        for index in sparks.indices {
            var spark = sparks[index]
            spark.age += dt
            spark.velocity *= max(0, 1 - spark.drag * dt)
            spark.velocity.y -= spark.gravity * dt
            spark.position += spark.velocity * dt
            if spark.swerveRate > 0 {
                spark.position += spark.swerve * sin(spark.age * spark.swerveRate) * dt
                children.append(Spark(
                    position: spark.position, velocity: .zero, color: spark.color * 0.7,
                    life: 0.4, size: 0.14, gravity: 1
                ))
            }

            // Palm shells leave a thick tail behind each arm.
            if spark.size > 0.5 {
                for _ in 0..<2 {
                    children.append(Spark(
                        position: spark.position, velocity: random.direction() * 0.6,
                        color: spark.color, life: 0.7, size: 0.18
                    ))
                }
            }

            guard spark.age < spark.life, spark.position.y > 0 else {
                if spark.crackles {
                    for _ in 0..<2 {
                        children.append(Spark(
                            position: spark.position, velocity: random.direction() * 3,
                            color: [1.0, 0.95, 0.8], life: random.float(0.1...0.35), size: 0.12
                        ))
                    }
                }
                continue
            }
            sparks[live] = spark
            live += 1
        }
        sparks.removeLast(sparks.count - live)
        for child in children { add(child) }
    }
}
