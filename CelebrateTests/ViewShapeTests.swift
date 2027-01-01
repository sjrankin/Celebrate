import Testing
@testable import Celebrate

struct ViewShapeTests {
    /// The highest that rockets fired in a view of this shape are headed.
    private func highestApex(aspect: Float) -> Float {
        var simulation = Simulation(seed: 3, scene: .plain, automatic: false)
        simulation.apply(.viewShape(aspect: aspect))
        for _ in 0..<60 { simulation.apply(.launch(style: .peony, x: 0, z: -10)) }
        return simulation.rockets.map { $0.position.y + $0.velocity.y * $0.fuse }.max() ?? 0
    }

    @Test func rocketsClimbHigherWhereThereIsMoreSky() {
        #expect(highestApex(aspect: 16 / 9) > 42)
        #expect(highestApex(aspect: 0.6) > highestApex(aspect: 16 / 9) + 15)
    }

    @MainActor
    @Test func theShapeOfTheViewIsPartOfTheShow() {
        let session = ShowSession(seed: 3)
        session.setViewAspect(0.6)
        session.startOver(seed: 4)
        #expect(session.simulation.viewAspect == 0.6)
        #expect(session.currentShow.events.map(\.action) == [.viewShape(aspect: 0.6)])
    }
}
