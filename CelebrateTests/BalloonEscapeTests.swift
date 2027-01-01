import Testing
@testable import Celebrate

struct BalloonEscapeTests {
    @Test func balloonsBreakLooseEverySixtyToNinetySeconds() {
        var starts: [Float] = []
        for second in 0...900 {
            let escape = BalloonEscape.latest(seed: 4, time: Float(second), balloonCount: 28)
            if let escape, escape.start != starts.last { starts.append(escape.start) }
        }
        #expect(starts.count >= 9)
        #expect(EventTiming.normal.balloonInterval.contains(starts[0]))
        #expect(zip(starts, starts.dropFirst()).allSatisfy {
            EventTiming.normal.balloonInterval.contains($1 - $0)
        })
    }

    @Test func theRunawayIsReplacedAfterTenSeconds() throws {
        let balloons = [Balloon(position: [0, 7, 0], color: [1, 0, 0])]
        let escape = try #require(BalloonEscape.latest(seed: 4, time: 95, balloonCount: 1))
        func spheres(after seconds: Float) -> Int {
            balloons.instances(seed: 4, time: escape.start + seconds)[.sphere]?.count ?? 0
        }
        #expect(spheres(after: 5) == 1)
        #expect(spheres(after: 12) == 2)
        #expect(spheres(after: 30) == 1)
    }
}
