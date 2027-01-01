import Testing
@testable import Celebrate

struct LaunchPadTests {
    private let pasture: [SIMD3<Float>] = [[6, 0, 6], [13, 0, 12], [19, 0, 3]]

    private func starts(salt: UInt64, interval: ClosedRange<Float>) -> [Float] {
        var starts: [Float] = []
        for second in 0...2_000 {
            let found = Occurrence.latest(
                seed: 9, salt: salt, interval: interval, time: Float(second)
            )
            if let found, found.start != starts.last { starts.append(found.start) }
        }
        return starts
    }

    @Test func occurrencesKeepToTheirInterval() {
        let timing = EventTiming.normal
        for interval in [timing.rocketInterval, timing.saucerInterval] {
            let found = starts(salt: 1, interval: interval)
            #expect(found.count > 5)
            #expect(zip(found, found.dropFirst()).allSatisfy { interval.contains($1 - $0) })
        }
    }

    @Test func aLaunchedRocketIsReplaced() throws {
        let launch = try #require(Occurrence.latest(
            seed: 9, salt: 0x0A57_0001, interval: EventTiming.normal.rocketInterval, time: 200
        ))
        func rocket(_ seconds: Float) -> PadRocket {
            .state(seed: 9, time: launch.start + seconds)
        }
        #expect(rocket(1).offset.y == 0 && rocket(1).flame > 0)
        #expect(rocket(8).offset.y > 10)
        #expect(!rocket(18).isPresent)
        #expect(rocket(25).isRolling && rocket(25).offset.x < 0)
        #expect(rocket(40) == PadRocket())
    }

    @Test func cowsWanderAboutTheirPasture() {
        let home: SIMD3<Float> = [10, 0, 5]
        let spots = (0..<120).map {
            SaucerVisit.Cow.grazing(around: home, index: 1, seed: 9, time: Float($0)).position
        }
        #expect(Set(spots.map(\.x)).count > 30)
        #expect(spots.allSatisfy { abs($0.x - home.x) <= 4 && abs($0.z - home.z) <= 3 })
        // No jumps: a cow only ever walks.
        #expect(zip(spots, spots.dropFirst()).allSatisfy { abs($0.x - $1.x) < 2.5 })
    }

    @Test func eachLiftoffRoarsOnce() {
        var simulation = Simulation(seed: 9, scene: .launchPad, automatic: false)
        var roars = 0
        for _ in 0..<(181 * Show.stepsPerSecond) {
            simulation.advance()
            roars += simulation.cues.count { $0.kind == .rocket }
            simulation.cues.removeAll()
        }
        // The first launch is within three minutes, and another may have followed it.
        #expect((1...3).contains(roars))
    }

    @Test func theSaucerWarblesForAsLongAsItIsAbout() throws {
        let visit = try #require(SaucerVisit.latest(seed: 9, time: 300))
        let cues = SaucerVisit.sounds(
            seed: 9, from: visit.start, to: visit.start + SaucerVisit.duration, pasture: pasture
        )
        #expect(cues.count { $0.kind == .saucer } == 13)
    }

    @Test func legsMoveOnlyWhileWalking() {
        var strides = 0
        for tenth in 0..<1_200 {
            let time = Float(tenth) / 10
            func cow(_ at: Float) -> SaucerVisit.Cow {
                .grazing(around: [0, 0, 0], index: 2, seed: 9, time: at)
            }
            if cow(time).stride != 0 {
                strides += 1
                #expect(cow(time).position != cow(time + 0.05).position)
            }
        }
        #expect(strides > 50)
    }

    @Test func eachCowTakenMoosOnceOrTwice() {
        var simulation = Simulation(seed: 9, scene: .launchPad, automatic: false)
        var moos = 0
        // One whole visit: the first begins by 270 seconds, the next no sooner than 420.
        for _ in 0..<(330 * Show.stepsPerSecond) {
            simulation.advance()
            moos += simulation.cues.count { $0.kind == .moo }
            simulation.cues.removeAll()
        }
        #expect((2...4).contains(moos))
    }

    @Test func theSaucerTakesTwoCowsAndOthersWalkIn() throws {
        let visit = try #require(Occurrence.latest(
            seed: 9, salt: 0x0F0_0002, interval: EventTiming.normal.saucerInterval,
            time: 300
        ))
        func state(_ seconds: Float) -> SaucerVisit {
            .state(seed: 9, time: visit.start + seconds, pasture: pasture)
        }
        #expect(state(3).saucer != nil && state(3).beam == nil)
        #expect(state(25).beam != nil)
        #expect(state(25).cows.contains { $0.position.y > 1 })
        #expect(state(50).saucer == nil)
        #expect(state(50).cows.count == pasture.count - 2)
        #expect(state(90).cows.count == pasture.count)
    }
}
