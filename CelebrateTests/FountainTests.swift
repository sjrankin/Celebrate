import Testing
@testable import Celebrate

struct FountainTests {
    @Test func fountainsAreLitAboutOnceAMinuteAndBurnOut() {
        var simulation = Simulation(seed: 3, scene: .plain, automatic: true)
        var lit: [Float] = []
        var wasBurning = false
        for _ in 0..<(200 * Show.stepsPerSecond) {
            simulation.advance()
            let isBurning = !simulation.fountains.isEmpty
            if isBurning && !wasBurning { lit.append(simulation.time) }
            wasBurning = isBurning
        }
        #expect(lit.count == 3)
        #expect(zip(lit, lit.dropFirst()).allSatisfy { (53...67).contains($1 - $0) })
    }

    @Test func noFountainsWhenFireworksAreNotAutomatic() {
        var simulation = Simulation(seed: 3, scene: .plain, automatic: false)
        for _ in 0..<(70 * Show.stepsPerSecond) { simulation.advance() }
        #expect(simulation.fountains.isEmpty)
    }
}
