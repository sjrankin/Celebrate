import Testing
import simd
@testable import Celebrate

struct SimulationTests {
    @Test func messagePointsStayInsideTheirBox() {
        let points = [SIMD2<Float>].points(spelling: "Happy New Year to everyone everywhere")
        #expect(points.count > 500)
        #expect(points.count <= 3_600)
        #expect(points.allSatisfy { abs($0.x) <= 0.5 && abs($0.y) <= 0.25 })
    }

    @Test func blankMessageHasNoPoints() {
        #expect([SIMD2<Float>].points(spelling: "  \n ").isEmpty)
    }

    @Test func messageComesFromShellsThatBurstAboveIt() {
        var simulation = Simulation(seed: 3, scene: .newYear, automatic: false)
        simulation.apply(.message("GO"))
        #expect(simulation.rockets.count == Simulation.messageShellCount)
        #expect(simulation.embers.isEmpty)

        for _ in 0..<150 { simulation.advance() }
        #expect(simulation.rockets.isEmpty)
        #expect(!simulation.embers.isEmpty)
        #expect(simulation.embers.allSatisfy { $0.burstPosition.y > $0.target.y })
    }

    @Test func fallingEmbersSettleIntoTheWords() {
        var simulation = Simulation(seed: 3, scene: .newYear, automatic: false)
        simulation.apply(.message("Happy New Year"))
        let steps = Int(Simulation.formingTime * Float(Show.stepsPerSecond)) + 5
        for _ in 0..<steps { simulation.advance() }
        #expect(simulation.embers.count > 2_000)
        #expect(simulation.embers.allSatisfy {
            abs($0.position.x - $0.target.x) < 0.01 && abs($0.position.y - $0.target.y) < 0.01
        })
    }

    @Test func messageEmbersFallAndBurnOut() {
        var simulation = Simulation(seed: 3, scene: .newYear, automatic: false)
        simulation.apply(.message("GO"))
        for _ in 0..<1_200 { simulation.advance() }
        #expect(simulation.embers.isEmpty)
    }

    @Test func aNewMessageReplacesOneStillOnItsWayUp() {
        var simulation = Simulation(seed: 3, scene: .newYear, automatic: false)
        simulation.apply(.message("ONE"))
        simulation.apply(.message("TWO"))
        #expect(simulation.rockets.count == Simulation.messageShellCount)
    }

    @Test func ringsFaceEveryWay() {
        var simulation = Simulation(seed: 3, scene: .newYear, automatic: false)
        var facings: [Float] = []
        for _ in 0..<40 {
            simulation.sparks.removeAll()
            simulation.apply(.launch(style: .ring, x: 0, z: -10))
            while !simulation.rockets.isEmpty { simulation.advance() }
            // The ring's own sparks are the large ones; two of them give its plane.
            let ring = simulation.sparks.filter { $0.size > 0.25 }
            let normal = simd_normalize(simd_cross(ring[0].velocity, ring[55].velocity))
            facings.append(abs(normal.z))
        }
        #expect(facings.contains { $0 > 0.8 })
        #expect(facings.contains { $0 < 0.3 })
    }

    @Test func rocketBurstsIntoSparks() {
        var simulation = Simulation(seed: 3, scene: .newYear, automatic: false)
        simulation.apply(.launch(style: .peony, x: 0, z: -10))
        for _ in 0..<100 { simulation.advance() }
        #expect(simulation.rockets.isEmpty)
        #expect(simulation.sparks.count > 300)
        #expect(simulation.sparks.count <= Simulation.sparkLimit)
    }
}
