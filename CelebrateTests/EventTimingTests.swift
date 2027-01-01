import Testing
@testable import Celebrate

struct EventTimingTests {
    @Test func quickEventsAreCountedFromWhenTheSwitchIsTurnedOn() throws {
        var simulation = Simulation(seed: 9, scene: .launchPad, automatic: false)
        for _ in 0..<600 { simulation.advance() }
        simulation.apply(.quickEvents(true))
        #expect(abs(simulation.timing.since - 10) < 0.01)

        let launch = try #require(
            PadRocket.latest(seed: 9, time: 47, timing: simulation.timing)
        )
        #expect((29...46).contains(launch.start))
        #expect(PadRocket.latest(seed: 9, time: 28, timing: simulation.timing) == nil)
    }

    @Test func quickWaitsLeaveRoomForEachAct() {
        let quick = EventTiming.quick
        #expect(quick.rocketInterval.lowerBound >= quick.rollOutStart + quick.rollOutDuration)
        #expect(quick.saucerInterval.lowerBound >= SaucerVisit.duration)
        #expect(quick.saucerInterval.lowerBound >= quick.cowsReturn + quick.cowsWalk)
    }

    @Test func theSwitchLeavesTheFireworksAlone() {
        var plain = Simulation(seed: 5, scene: .newYear, automatic: true)
        var quick = plain
        quick.apply(.quickEvents(true))
        for _ in 0..<600 {
            plain.advance()
            quick.advance()
        }
        #expect(plain.sparks == quick.sparks)
    }
}
