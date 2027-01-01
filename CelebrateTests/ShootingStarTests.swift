import Testing
@testable import Celebrate

struct ShootingStarTests {
    @Test func oneAppearsEveryFiftyToEightySeconds() {
        var starts: [Float] = []
        var wasThere = false
        for tenth in 0..<6_000 {
            let time = Float(tenth) / 10
            let star = ShootingStar.current(seed: 7, time: time, timing: .normal, aspect: 1.6)
            if star != nil && !wasThere { starts.append(time) }
            wasThere = star != nil
        }
        #expect(starts.count >= 7)
        #expect(zip(starts, starts.dropFirst()).allSatisfy { (49.8...80.2).contains($1 - $0) })
    }
}
