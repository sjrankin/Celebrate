import Foundation
import simd

extension Array where Element == Sprite {
    /// Everything that glows or drifts at this moment.
    static func sprites(for simulation: Simulation) -> Self {
        var result: Self = []
        result.reserveCapacity(
            simulation.sparks.count + simulation.embers.count + 1_600
        )
        result.appendWeather(for: simulation.scene, time: simulation.time)

        for rocket in simulation.rockets {
            result.append(Sprite(at: rocket.position, radius: 0.3, color: [6, 4.5, 2.5],
                                 velocity: rocket.velocity))
        }
        for spark in simulation.sparks {
            let fade = 1 - spark.age / spark.life
            // White hot at first, then the shell's color.
            let hot = Swift.max(0, 1 - spark.age * 4)
            let color = simd_mix(spark.color, [1, 1, 1], SIMD3(repeating: hot))
            // A burst's sparks all start on one spot; ramping up avoids a white blob there.
            let opening = Swift.min(1, 0.12 + spark.age * 7)
            // Cap the size so the heads of palm shells stay as points rather than blobs.
            let radius = Swift.min(spark.size, 0.28) * (0.4 + 0.6 * fade)
            result.append(Sprite(at: spark.position, radius: radius,
                                 color: color * (3.5 * fade * opening), velocity: spark.velocity))
        }
        for ember in simulation.embers {
            result.append(sprite(for: ember))
        }
        return result
    }

    private static func sprite(for ember: Ember) -> Sprite {
        let flicker = 0.8 + 0.2 * sin(ember.age * 11 + ember.phase)
        guard !ember.isShowing else {
            // The shell's color at the burst, turning into the message's color on the way down.
            let settled = Swift.min(1, ember.age / Swift.max(ember.arrival, 0.1))
            let color = simd_mix(ember.shellColor, ember.color,
                                 SIMD3(repeating: settled * settled))
            let burst = Swift.max(0, 1 - ember.age / Ember.burstTime)
            // Thousands start on the same spot, so each begins faint to avoid a white blob.
            let opening = Swift.min(1, 0.1 + ember.age * 4)
            return Sprite(at: ember.position, radius: 0.15,
                          color: color * ((1.8 + burst) * opening * flicker),
                          velocity: ember.velocity)
        }
        let fallen = Swift.min(1, (ember.age - ember.release) / ember.fallLife)
        // Cooling: from the message color through orange to a dull red.
        let orange: SIMD3<Float> = [1.0, 0.42, 0.06]
        let red: SIMD3<Float> = [0.5, 0.05, 0.0]
        let cooled = fallen < 0.4
            ? simd_mix(ember.color, orange, SIMD3(repeating: fallen / 0.4))
            : simd_mix(orange, red, SIMD3(repeating: (fallen - 0.4) / 0.6))
        return Sprite(at: ember.position, radius: 0.13 * (1 - fallen * 0.5),
                      color: cooled * (2.4 * (1 - fallen) * flicker), velocity: ember.velocity)
    }
}
