import simd

extension Array where Element == Balloon {
    /// The solids for every balloon and its string at this moment.
    func instances(
        seed: UInt64, time: Float, timing: EventTiming = .normal
    ) -> [MeshKind: [MeshInstance]] {
        var scene = SceneLayout(atmosphere: .none, seed: 0)
        let escape = BalloonEscape.latest(
            seed: seed, time: time, balloonCount: count, timing: timing
        )
        for (index, balloon) in enumerated() {
            let flight = escape?.balloon == index ? time - (escape?.start ?? 0) : nil
            if let flight, flight < BalloonEscape.flightTime {
                // Rising faster and faster, swaying as it goes, trailing its broken string.
                let drift = SIMD3<Float>(
                    sin(flight * 1.3) * 1.2 + flight * 0.5, flight * 2.2 + flight * flight * 0.12, 0
                )
                scene.balloon(balloon.position + drift, color: balloon.color, stringLength: 3)
            }
            let delay = timing.balloonReplacementDelay
            if let flight, flight < delay { continue }
            // A replacement swells to full size over a second.
            let size = flight.map { Swift.min(1, $0 - delay + 0.1) } ?? 1
            // Tied balloons bob gently.
            let bob = SIMD3<Float>(0, sin(time * 1.1 + Float(index)) * 0.2, 0)
            let spot = balloon.position + bob
            scene.balloon(spot, color: balloon.color, stringLength: spot.y - 1.2, size: size)
        }
        return scene.instances
    }
}
