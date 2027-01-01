import Testing
@testable import Celebrate

struct CryptidTests {
    @Test func theyStrollAcrossAboutOnceAMinute() throws {
        for kind in [SceneKind.winter, .forest, .snowfield] {
            let cryptid = try #require(SceneLayout.layout(for: kind).cryptid)
            var appearances: [Int] = []
            var wasOut = false
            for second in 0..<300 {
                let isOut = cryptid.walk(seed: 5, time: Float(second), timing: .normal) != nil
                if isOut && !wasOut { appearances.append(second) }
                wasOut = isOut
            }
            #expect((4...5).contains(appearances.count))
            #expect(zip(appearances, appearances.dropFirst())
                .allSatisfy { (51...69).contains($1 - $0) })
        }
    }
}
