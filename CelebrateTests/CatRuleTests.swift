import Testing
import simd
@testable import Celebrate

/// The rules for every cat in every scene: mostly walking, only now and then up on
/// something, never through anything, and legs still unless walking.
struct CatRuleTests {
    @Test(arguments: SceneKind.allCases)
    func catsKeepToTheRules(kind: SceneKind) throws {
        let scene = SceneLayout.layout(for: kind)
        let cats = scene.animals.enumerated().filter { $0.element.species == .cat }
        var climbs = 0
        for (index, cat) in cats {
            let rounds = try #require(cat.rounds)
            #expect(rounds.stops.count >= 5)
            var up = 0
            var faults = 0
            var last = cat.walk(index: index, seed: 11, time: 0)
            let ticks = 12_000
            for tick in 1..<ticks {
                let walk = cat.walk(index: index, seed: 11, time: Float(tick) / 20)
                let spot = SIMD2(walk.position.x, walk.position.z)
                if walk.position.y == 0
                    && scene.obstacles.contains(where: { $0.covers(spot, margin: 0.2) }) {
                    faults += 1
                }
                let moved = simd_distance(walk.position, last.position)
                if walk.stride != 0 && (walk.position.y != 0 || moved == 0) { faults += 1 }
                if moved > 0.6 { faults += 1 }
                if moved == 0 && walk.position.y > 0.4 { up += 1 }
                last = walk
            }
            #expect(faults == 0)
            #expect(up < ticks / 3)
            if up > 0 { climbs += 1 }
        }
        if kind == .autumn { #expect(climbs == cats.count) }
    }
}
