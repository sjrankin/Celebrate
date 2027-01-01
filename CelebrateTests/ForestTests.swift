import Testing
import simd
@testable import Celebrate

struct ForestTests {
    @Test func bearsAndFoxesStayOutOfTheCampfire() {
        let animals = SceneLayout.layout(for: .forest).animals
        #expect(animals.contains { $0.species == .bear })
        #expect(animals.contains { $0.species == .fox })
        var closest = Float.infinity
        for (index, animal) in animals.enumerated() {
            for second in 0..<1_200 {
                let spot = animal.walk(index: index, seed: 11, time: Float(second)).position
                closest = min(closest, simd_distance(SIMD2(spot.x, spot.z), [0, 2]))
            }
        }
        #expect(closest > 3, "closest \(closest)")
    }
}
