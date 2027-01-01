import Testing
@testable import Celebrate

struct PinwheelTests {
    @Test func pinwheelsComeAndGoWithTheFountains() {
        var simulation = Simulation(seed: 4, scene: .plain, automatic: true)
        var sawWheels = false
        for _ in 0..<(100 * Show.stepsPerSecond) {
            simulation.advance()
            #expect(simulation.pinwheels.isEmpty == simulation.fountains.isEmpty)
            sawWheels = sawWheels || !simulation.pinwheels.isEmpty
        }
        #expect(sawWheels)
    }

    @Test func atAWeddingTheyKeepToTheSides() {
        var simulation = Simulation(seed: 4, scene: .wedding, automatic: true)
        while simulation.pinwheels.isEmpty { simulation.advance() }
        #expect(simulation.pinwheels.allSatisfy { abs($0.position.x) > 18 })
    }

    @Test func noneWhenFireworksAreNotAutomatic() {
        var simulation = Simulation(seed: 4, scene: .plain, automatic: false)
        for _ in 0..<(40 * Show.stepsPerSecond) { simulation.advance() }
        #expect(simulation.pinwheels.isEmpty)
    }
}
