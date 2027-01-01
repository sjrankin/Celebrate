import Testing
import simd
@testable import Celebrate

struct BirdTests {
    @Test func birdsPerchWalkFlyAndComeFromAfar() {
        let birds = SceneLayout.layout(for: .forest).birds
        #expect(birds.contains { $0.kind == .owl })
        var perched = 0, walking = 0, flying = 0, arrivals = 0
        for (index, bird) in birds.enumerated() {
            var last = bird.pose(index: index, seed: 11, time: 0)
            var cameFromAfar = false
            for tick in 1..<6_000 {
                let pose = bird.pose(index: index, seed: 11, time: Float(tick) / 20)
                if let pose {
                    if last == nil { cameFromAfar = abs(pose.position.x) > 70 }
                    if pose.isFlying { flying += 1 }
                    if !pose.isFlying && pose.position.y > 3 { perched += 1 }
                    if !pose.isFlying && pose.position.y < 1 { walking += 1 }
                    if cameFromAfar && abs(pose.position.x) < 35 {
                        arrivals += 1
                        cameFromAfar = false
                    }
                }
                last = pose
            }
        }
        #expect(perched > 0 && walking > 0 && flying > 0)
        #expect(arrivals > 5)
    }
}
