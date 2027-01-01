import Testing
@testable import Celebrate

@MainActor
struct ShowSessionTests {
    private func run(_ session: ShowSession, steps: Int) {
        for _ in 0..<steps { session.advance() }
    }

    @Test func replayMatchesTheLiveShow() {
        let live = ShowSession(seed: 42)
        run(live, steps: 50)
        live.perform(.message("Hi"))
        run(live, steps: 30)
        live.perform(.launch(style: .crackle, x: 2, z: -12))
        live.perform(.changeScene(.autumn))
        live.perform(.camera(CameraPose(yaw: 0.4)))
        run(live, steps: 250)

        let replay = ShowSession(seed: 0)
        replay.replay(live.currentShow)
        run(replay, steps: 330)

        #expect(replay.simulation.sparks == live.simulation.sparks)
        #expect(replay.simulation.embers.map(\.position) == live.simulation.embers.map(\.position))
        #expect(replay.simulation.camera == live.simulation.camera)
        #expect(replay.scene == .autumn)
    }

    @Test func actionsAreIgnoredDuringReplayUntilTakenOver() {
        let session = ShowSession(seed: 1)
        var show = Show(seed: 1, automatic: false)
        show.duration = 100
        show.record(.changeScene(.spring), at: 80)
        session.replay(show)
        run(session, steps: 10)

        session.perform(.changeScene(.winter))
        #expect(session.scene == .newYear)

        session.takeOver()
        #expect(session.currentShow.events.isEmpty)
        session.perform(.changeScene(.winter))
        #expect(session.scene == .winter)
    }

    @Test func replayEndsAtTheShowsLength() {
        let session = ShowSession(seed: 1)
        var show = Show(seed: 1)
        show.duration = 20
        session.replay(show)
        run(session, steps: 21)
        #expect(!session.isReplaying)
    }
}
