import Testing
import simd
@testable import Celebrate

struct LighthouseTests {
    @Test func theBeamStartsAtTheLampAndGoesRound() throws {
        let scene = SceneLayout.layout(for: .newYear)
        let lamp = try #require(scene.lighthouse) + SceneLayout.lampOffset
        var directions: [SIMD3<Float>] = []
        for time in [Float(0), 2.25, 4.5] {
            var content = MovingContent()
            content.addBeam(from: lamp, time: time)
            let beam = try #require(content.beams.first)
            let point = beam.model * SIMD4(0, 1, 0, 1)
            #expect(distance(SIMD3(point.x, point.y, point.z), lamp) < 0.01)
            let end = beam.model * SIMD4(0, 0, 0, 1)
            directions.append(normalize(SIMD3(end.x, end.y, end.z) - lamp))
        }
        // A quarter turn apart, and always level.
        #expect(abs(dot(directions[0], directions[1])) < 0.01)
        #expect(dot(directions[0], directions[2]) < -0.99)
        #expect(directions.allSatisfy { abs($0.y) < 0.01 })
    }

    @Test func aTallViewHasNoLighthouse() {
        let scene = SceneLayout.layout(for: .newYear)
        let wide = scene.moving(seed: 1, time: 3, aspect: 1.6)
        #expect(!wide.beams.isEmpty)
        #expect(wide.spot != nil)
        let tall = scene.moving(seed: 1, time: 3, aspect: 0.5)
        #expect(tall.beams.isEmpty)
        #expect(tall.spot == nil)
        #expect(tall.instances.isEmpty)
    }

    @Test func theKeeperWavesForHalfAMinuteEveryTwoMinutes() {
        var waving: [Int] = []
        for tenth in 0..<4_000 {
            let time = Float(tenth) / 10
            if LighthouseKeeper.state(time: time, timing: .normal)?.isWaving == true {
                waving.append(tenth)
            }
        }
        let starts = waving.enumerated()
            .filter { $0.offset == 0 || waving[$0.offset - 1] != $0.element - 1 }
            .map(\.element)
        #expect(starts == [170, 1_370, 2_570, 3_770])
        #expect(waving.filter { $0 < 1_000 }.count == 300)
        #expect(LighthouseKeeper.state(time: 60, timing: .normal) == nil)
    }
}
