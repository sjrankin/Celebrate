import Foundation
import simd

extension Simulation {
    /// Where the middle of a message hangs in the sky.
    static let messageCenter: SIMD3<Float> = [0, 25, 0]
    static let messageWidth: Float = 46
    /// Rockets sent up to write one message, in two staggered rows.
    static let messageShellCount = 14
    /// Time from launch until the words are complete, in seconds.
    static let formingTime: Float = 5.4

    /// Sends up a volley of shells whose falling embers settle into the words of `text`.
    mutating func spell(_ text: String) {
        let points = [SIMD2<Float>].points(spelling: text, limit: 4_200)
        guard !points.isEmpty else { return }
        clearMessage()

        // The words face the viewer, wherever the viewer is standing.
        let right = SIMD3<Float>(cos(camera.yaw), 0, -sin(camera.yaw))
        let up = SIMD3<Float>(0, 1, 0)
        let firstColor = randomColor()
        let lastColor = randomColor()

        let xs = points.map(\.x)
        let left = xs.min() ?? 0
        let span = max((xs.max() ?? 0) - left, 0.01)
        let top = (points.map(\.y).max() ?? 0) * Self.messageWidth

        let count = Self.messageShellCount
        var shells = Array(
            repeating: MessageShell(formedTime: time + Self.formingTime), count: count
        )
        for point in points {
            // Neighboring shells overlap, so no seams show between their embers.
            let across = (point.x - left) / span * Float(count - 1) + random.float(-1.2...1.2)
            let index = min(max(Int(across.rounded()), 0), count - 1)
            shells[index].targets.append(
                Self.messageCenter
                    + right * (point.x * Self.messageWidth)
                    + up * (point.y * Self.messageWidth)
                    + random.direction() * 0.06
            )
            shells[index].colors.append(
                simd_mix(firstColor, lastColor, SIMD3(repeating: point.x + 0.5))
            )
        }

        for (index, shell) in shells.enumerated() {
            let along = left + span * Float(index) / Float(count - 1)
            let row: Float = index.isMultiple(of: 2) ? 0 : 1
            let apex = Self.messageCenter
                + right * (along * Self.messageWidth + random.float(-1...1))
                + up * (top + 3 + row * 3 + random.float(-0.5...1))
            let start = SIMD3<Float>(apex.x, 0.5, apex.z)
            let fuse = 1.1 + row * 0.45 + random.float(0...0.3)
            addLaunchSound(x: apex.x, volume: 0.15)
            rockets.append(Rocket(
                position: start,
                velocity: (apex - start) / fuse,
                color: randomColor(),
                style: .peony,
                fuse: fuse,
                message: shell
            ))
        }
    }

    /// Lets go of any message that is still up, so that two never overlap.
    private mutating func clearMessage() {
        for index in embers.indices where embers[index].isShowing {
            embers[index].release = embers[index].age
        }
        rockets.removeAll { $0.message != nil }
    }

    /// Turns a message shell that has reached the top into its embers.
    mutating func scatter(_ shell: MessageShell, from rocket: Rocket) {
        flashes.append(Flash(position: rocket.position, color: rocket.color, intensity: 0.25))

        // Quieter than a lone shell, because a whole volley goes off together.
        cues.append(SoundCue(.burst, x: rocket.position.x, volume: 0.3))

        // A ring of ordinary sparks so that each shell reads as a full burst.
        for _ in 0..<130 {
            let direction = random.direction()
            add(Spark(
                position: rocket.position + direction * random.float(0.3...1.4),
                velocity: direction * random.float(9...13),
                color: rocket.color, life: random.float(0.9...1.6), size: 0.18
            ))
        }

        let remaining = shell.formedTime - time
        for (target, color) in zip(shell.targets, shell.colors) {
            let direction = random.direction()
            let velocity = direction * random.float(6...15)
            // A shell has some size, so its embers do not all start on one spot.
            let origin = rocket.position + direction * random.float(0.2...1.5)
            embers.append(Ember(
                burstPosition: origin,
                burstVelocity: velocity,
                target: target,
                position: origin,
                velocity: velocity,
                shellColor: rocket.color,
                color: color,
                arrival: remaining - random.float(0...0.8),
                release: remaining + random.float(2.2...4),
                fallLife: random.float(2.2...4.5),
                phase: random.float(0...(2 * .pi))
            ))
        }
    }

    mutating func moveEmbers(_ dt: Float) {
        for index in embers.indices {
            var ember = embers[index]
            ember.age += dt
            if ember.isShowing {
                let previous = ember.position
                ember.position = Self.formingPosition(of: ember)
                ember.velocity = (ember.position - previous) / dt
            } else {
                let sway = sin(ember.age * 3 + ember.phase)
                ember.velocity.x += (sway * 1.6 + 0.5) * dt
                ember.velocity.y -= Self.gravity * 0.35 * dt
                ember.velocity *= 1 - 0.9 * dt
                ember.position += ember.velocity * dt
            }
            // Falling embers shed the odd spark.
            let shedding = !ember.isShowing || ember.age < ember.arrival
            if shedding && random.float(0...1) < 0.003 {
                add(Spark(
                    position: ember.position, velocity: random.direction() * 0.7,
                    color: [1.0, 0.5, 0.15], life: 0.5, size: 0.1
                ))
            }
            embers[index] = ember
        }
        embers.removeAll { $0.isSpent || $0.position.y < 0 }
    }

    /// Where an ember is while it bursts outward and then falls into its place.
    static func formingPosition(of ember: Ember) -> SIMD3<Float> {
        let drag = Ember.burstDrag
        let flying = min(ember.age, Ember.burstTime)
        let travelled = (1 - exp(-drag * flying)) / drag
        let burst = ember.burstPosition + ember.burstVelocity * travelled
            - SIMD3(0, flying * flying * 1.5, 0)
        guard ember.age > Ember.burstTime else { return burst }

        // A smooth curve from the end of the burst down to the target, easing to a stop.
        let duration = max(ember.arrival - Ember.burstTime, 0.1)
        let u = min((ember.age - Ember.burstTime) / duration, 1)
        let leaving = (ember.burstVelocity * exp(-drag * Ember.burstTime)
            - SIMD3(0, Ember.burstTime * 3, 0)) * duration
        let u2 = u * u, u3 = u2 * u
        let fromStart = burst * (2 * u3 - 3 * u2 + 1)
        let fromLeaving = leaving * (u3 - 2 * u2 + u)
        let toTarget = ember.target * (-2 * u3 + 3 * u2)
        return fromStart + fromLeaving + toTarget
    }
}
