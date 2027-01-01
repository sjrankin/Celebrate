import Testing
@testable import Celebrate

struct FrameRateCounterTests {
    @Test func reportsOnceASecond() {
        var counter = FrameRateCounter()
        let reports = (0...180).compactMap { counter.frame(at: Double($0) / 60) }
        #expect(reports.count >= 2)
        #expect(reports.allSatisfy { $0 == 60 })
    }
}
