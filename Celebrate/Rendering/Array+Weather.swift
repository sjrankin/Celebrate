import Foundation
import simd

extension Array where Element == Sprite {
    /// Snow, petals, leaves, and the like. Positions depend only on the time, so replays match.
    mutating func appendWeather(for scene: SceneKind, time: Float) {
        var random = SeededGenerator(seed: 99)
        let count: Int
        let colors: [SIMD3<Float>]
        let radius: Float
        let fallSpeed: Float
        let opacity: Float
        switch scene {
        case .winter, .snowfield, .boxingDay, .winterSolstice:
            (count, colors, radius, fallSpeed, opacity) = (1_500, [[0.8, 0.85, 1]], 0.12, 2.2, 0.7)
        case .spring, .hanami:
            (count, colors, radius, fallSpeed, opacity) =
                (500, [[0.9, 0.45, 0.6], [1, 0.65, 0.75]], 0.17, 1.3, 0.9)
        case .autumn:
            (count, colors, radius, fallSpeed, opacity) =
                (320, [[0.8, 0.2, 0.02], [0.85, 0.5, 0.03]], 0.22, 1.8, 0.95)
        case .summer, .forest, .farm, .plain, .independenceDay, .launchPad:
            (count, colors, radius, fallSpeed, opacity) = (130, [[1.6, 1.9, 0.5]], 0.1, 0, 0)
        case .halloween:
            (count, colors, radius, fallSpeed, opacity) = (160, [[0.4, 1.6, 0.4]], 0.11, -0.5, 0)
        case .anniversary:
            (count, colors, radius, fallSpeed, opacity) =
                (220, [[0.75, 0.05, 0.12], [0.95, 0.35, 0.45]], 0.18, 1.2, 0.9)
        case .wedding:
            (count, colors, radius, fallSpeed, opacity) =
                (380, [[0.95, 0.95, 0.9], [0.95, 0.7, 0.75]], 0.15, 1.1, 0.85)
        case .birthday:
            (count, colors, radius, fallSpeed, opacity) = (
                420, [[1, 0.2, 0.25], [1, 0.8, 0.1], [0.2, 0.65, 1], [0.4, 0.95, 0.4]],
                0.14, 1.8, 0.9
            )
        case .valentine:
            (count, colors, radius, fallSpeed, opacity) =
                (260, [[1.0, 0.25, 0.45], [0.85, 0.05, 0.15], [1, 0.7, 0.78]], 0.17, 1.0, 0.85)
        case .easter:
            (count, colors, radius, fallSpeed, opacity) =
                (240, [[1, 0.75, 0.85], [0.98, 0.92, 0.6], [0.7, 0.85, 1]], 0.13, 0.8, 0.85)
        case .chineseNewYear:
            (count, colors, radius, fallSpeed, opacity) =
                (300, [[0.9, 0.05, 0.03], [1, 0.72, 0.1]], 0.14, 1.4, 0.9)
        case .holi:
            (count, colors, radius, fallSpeed, opacity) = (
                260, [[1, 0.1, 0.5], [1, 0.8, 0.05], [0.1, 0.8, 0.35], [0.15, 0.45, 1]],
                0.13, 0.6, 0.8
            )
        case .mayDay:
            (count, colors, radius, fallSpeed, opacity) =
                (220, [[1, 0.65, 0.75], [1, 0.95, 0.85]], 0.14, 1.1, 0.85)
        case .passover, .oktoberfest, .kwanzaa, .obon, .stPatricksDay:
            (count, colors, radius, fallSpeed, opacity) = (90, [[1.6, 1.7, 0.6]], 0.09, 0, 0)
        case .ghostFestival:
            (count, colors, radius, fallSpeed, opacity) = (120, [[0.3, 1.2, 1.1]], 0.1, -0.4, 0)
        case .town, .downtown:
            return
        case .hauntedForest:
            appendFog(time: time)
            return
        case .newYear:
            (count, colors, radius, fallSpeed, opacity) =
                (160, [[1.4, 1.1, 0.3], [1.2, 0.3, 0.8], [0.3, 0.9, 1.4]], 0.11, 1.5, 0.3)
        }

        // Fireflies and wisps stay near the ground.
        let ceiling: Float = fallSpeed <= 0 ? 9 : 36
        for index in 0..<count {
            let base = SIMD3<Float>(
                random.float(-55...55), random.float(0...ceiling), random.float(-35...40)
            )
            let phase = random.float(0...(2 * .pi))
            let speed = fallSpeed * random.float(0.6...1.4)
            var y = (base.y - speed * time).truncatingRemainder(dividingBy: ceiling)
            if y < 0 { y += ceiling }
            let position = SIMD3<Float>(
                base.x + sin(time * 0.7 + phase) * 1.8,
                fallSpeed == 0 ? 1 + base.y * 0.5 + sin(time + phase) : y,
                base.z + cos(time * 0.5 + phase) * 1.2
            )
            // Lights without a fall speed blink like fireflies.
            let blink: Float = opacity == 0 ? Swift.max(0, sin(time * 1.7 + phase * 3)) : 1
            append(Sprite(at: position, radius: radius,
                          color: colors[index % colors.count] * blink, opacity: opacity))
        }
    }
}
