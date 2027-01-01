import Testing
import simd
@testable import Celebrate

struct SafariTests {
    @Test func theBigGameKeepsClearOfTheRocks() {
        let animals = SceneLayout.layout(for: .plain).animals
        for species in [Animal.Species.lion, .tiger, .giraffe, .gazelle] {
            #expect(animals.contains { $0.species == species })
        }
        let rocks: [SIMD2<Float>] = [[-31, 3], [-11, -3], [4, 9], [24, -8], [31, 6]]
        for (index, animal) in animals.enumerated() {
            for second in 0..<600 {
                let spot = animal.walk(index: index, seed: 11, time: Float(second)).position
                #expect(rocks.allSatisfy { simd_distance($0, SIMD2(spot.x, spot.z)) > 4 })
            }
        }
    }

    @Test func thereAreCatsOnTheFarmAndAtHarvest() {
        let farm = SceneLayout.layout(for: .farm)
        #expect(farm.animals.count { $0.species == .cat } == 2)
        #expect(farm.windmillHub != nil)
        let harvest = SceneLayout.layout(for: .autumn).animals.filter { $0.species == .cat }
        #expect(harvest.count { $0.isStriped } == 2)
        #expect(harvest.count { !$0.isStriped } == 2)
    }
}
