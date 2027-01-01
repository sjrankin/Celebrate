import Testing
import simd
@testable import Celebrate

struct GatheringTests {
    @Test func marchersKeepApartAndNeverLeap() {
        for tick in 0..<800 {
            let time = Float(tick) / 10
            let spots = (0..<SceneLayout.marcherCount).map {
                SceneLayout.marcher($0, time: time).position
            }
            for (index, spot) in spots.enumerated() {
                #expect(abs(spot.x) < 14)
                #expect(spots.dropFirst(index + 1).allSatisfy { distance($0, spot) > 1.4 })
                #expect(distance(SceneLayout.marcher(index, time: time + 0.1).position, spot) < 0.2)
            }
        }
    }

    @Test func childrenKeepOffTheMatsAndOutOfEachOther() {
        let mats = SceneLayout.layout(for: .hanami).picnickers.map(\.position)
        for tick in 0..<600 {
            let time = Float(tick) / 10
            let spots = (0..<SceneLayout.childCount).map {
                SceneLayout.child($0, time: time).position
            }
            for (index, spot) in spots.enumerated() {
                #expect(mats.allSatisfy { distance($0, spot) > 1.5 })
                #expect(spots.dropFirst(index + 1).allSatisfy { distance($0, spot) > 1.2 })
            }
        }
    }

    @Test func thereArePicnickersAndATurningHeartWithinTheLights() throws {
        let hanami = SceneLayout.layout(for: .hanami)
        for activity in Picnicker.Activity.allCases {
            #expect(hanami.picnickers.contains { $0.activity == activity })
        }
        let anniversary = SceneLayout.layout(for: .anniversary)
        let heart = try #require(anniversary.spinningHearts.first)
        // The ring of lights is over fourteen across.
        #expect(heart.width < 10)
    }
}
