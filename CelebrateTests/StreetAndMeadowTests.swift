import Testing
import simd
@testable import Celebrate

struct StreetAndMeadowTests {
    @Test func thePoliceCarComesOnlyNowAndThen() {
        func visits(_ timing: EventTiming) -> Int {
            var count = 0
            var wasHere = false
            for second in 0..<360 {
                let isHere = Vehicle.traffic(seed: 3, time: Float(second), timing: timing)
                    .contains(where: \.isPolice)
                if isHere && !wasHere { count += 1 }
                wasHere = isHere
            }
            return count
        }
        #expect((3...5).contains(visits(.normal)))
        #expect(visits(.quick) > 10)
    }

    @Test func rabbitsLeaveAnEggAboutOnceAMinute() {
        let scene = SceneLayout.layout(for: .easter)
        func eggs(_ time: Float, _ timing: EventTiming = .normal) -> [EasterEgg] {
            EasterEgg.all(
                seed: 7, time: time, timing: timing, rabbits: scene.animals, firstIndex: 0
            )
        }
        #expect(eggs(50).isEmpty)
        #expect(eggs(200).count == 3)
        // Eggs stay where they were dropped.
        #expect(eggs(200).first == eggs(80).first)
        #expect(eggs(5_000).count == EasterEgg.limit)
        #expect(eggs(60, .quick).count >= 4)
    }

    @Test func theMastStandsOnTheTallestRoof() throws {
        let scene = SceneLayout.layout(for: .downtown)
        let tip = try #require(scene.mast)
        #expect(tip.y > 25)
    }

    @Test func theNewAnimalsAreAtHome() {
        func count(_ species: Animal.Species, in kind: SceneKind) -> Int {
            SceneLayout.layout(for: kind).animals.count { $0.species == species }
        }
        #expect(count(.cat, in: .halloween) > 0)
        #expect(count(.cat, in: .hauntedForest) > 0)
        #expect(count(.dog, in: .farm) > 0)
        #expect(count(.rabbit, in: .easter) == 5)
    }
}
