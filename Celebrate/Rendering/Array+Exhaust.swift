import simd

extension Array where Element == Sprite {
    /// Flame under a firing rocket and the smoke it leaves around the pad.
    static func exhaust(
        of rocket: PadRocket, at pad: SIMD3<Float>, time: Float, fadeTime: Float
    ) -> Self {
        guard let since = rocket.sinceIgnition else { return [] }
        var result: Self = []
        var random = SeededGenerator(seed: 77)

        if rocket.isPresent {
            for index in 0..<260 {
                // Each particle streams down from a nozzle, over and over.
                let age = (random.float(0...1) + time * 2.4).truncatingRemainder(dividingBy: 1)
                let nozzle: Float = [-2.1, 0, 2.1][index % 3]
                let spread = SIMD3<Float>(random.float(-1...1), 0, random.float(-1...1))
                let position = pad + rocket.offset
                    + [nozzle, 1.2 - age * 9, 0] + spread * (0.25 + age * 1.6)
                // Nothing burns below the ground.
                guard position.y > 0.2 else { continue }
                let color = simd_mix(SIMD3<Float>(4, 3.2, 1.6), [1.6, 0.35, 0.05],
                                     SIMD3(repeating: age))
                result.append(Sprite(
                    at: position, radius: 0.55 + age * 0.7,
                    color: color * (rocket.flame * (1 - age)), velocity: [0, -14, 0]
                ))
            }
        }

        // Smoke billows out along the ground, then thins.
        let fade = Swift.max(0, 1 - since / fadeTime)
        for _ in 0..<420 {
            let born = random.float(0...7)
            let angle = random.float(0...(2 * .pi))
            let reach = random.float(5...17)
            let lift = random.float(0.3...4)
            let age = since - born
            guard age > 0 else { continue }
            let travelled = 1 - exp(-age * 0.45)
            let position = pad + SIMD3<Float>(
                cos(angle) * reach * travelled,
                0.6 + lift * travelled + age * 0.15,
                sin(angle) * reach * 0.6 * travelled
            )
            let opacity = 0.2 * fade * Swift.min(1, age * 2)
            result.append(Sprite(
                at: position, radius: 0.8 + travelled * 2.2,
                color: SIMD3<Float>(0.45, 0.42, 0.42) * opacity, opacity: opacity
            ))
        }
        return result
    }
}
