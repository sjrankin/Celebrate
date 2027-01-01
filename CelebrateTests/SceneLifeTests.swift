import Testing
import simd
@testable import Celebrate

struct SceneLifeTests {
    /// Whether the outlines of two vehicles, seen from above, cross.
    private func overlap(_ first: Vehicle, _ second: Vehicle) -> Bool {
        func axes(_ vehicle: Vehicle) -> [SIMD2<Float>] {
            let along = SIMD2<Float>(cos(vehicle.turn), -sin(vehicle.turn))
            return [along, [-along.y, along.x]]
        }
        let apart = SIMD2(second.position.x - first.position.x,
                          second.position.z - first.position.z)
        return (axes(first) + axes(second)).allSatisfy { axis in
            let reach = [first, second].reduce(Float(0)) { total, vehicle in
                let own = axes(vehicle)
                return total + abs(simd_dot(own[0], axis)) * vehicle.length / 2
                    + abs(simd_dot(own[1], axis)) * Vehicle.width / 2
            }
            return abs(simd_dot(apart, axis)) < reach
        }
    }

    @Test func vehiclesNeverRunIntoEachOther() {
        var collisions: [String] = []
        for seed in [UInt64(1), 3, 11, 42, 99] {
            for tick in 0..<3_000 {
                let time = Float(tick) / 10
                let all = Vehicle.parked + Vehicle.traffic(seed: seed, time: time,
                                                           timing: .quick)
                for (index, vehicle) in all.enumerated() {
                    for other in all.dropFirst(index + 1) where overlap(vehicle, other) {
                        collisions.append("\(seed) \(time) \(vehicle.position) \(other.position)")
                    }
                }
            }
        }
        #expect(collisions.isEmpty, "\(collisions.prefix(8))")
    }

    @Test func vehiclesStopForRedLights() {
        // Every run that has to wait sets off on green, and stands still until then.
        let due: Float = 15
        let run = TrafficRun(due: due, isCross: false, after: nil)
        #expect(run.wait?.until == TrafficSignal.cycle)
        #expect(run.offset(at: 20) == 0)
        #expect(run.offset(at: 23) == 0)
        #expect(run.offset(at: 25) > 0)
        let behind = TrafficRun(due: due + 3, isCross: false, after: run)
        #expect(behind.offset(at: 23) == -TrafficRun.queueSpace)
        #expect(TrafficRun(due: 2, isCross: false, after: nil).wait == nil)
        // The two streets are never both let go.
        for tenth in 0..<480 {
            let time = Float(tenth) / 10
            #expect(TrafficSignal(isCross: false, time: time) == .red
                || TrafficSignal(isCross: true, time: time) == .red)
        }
    }

    @Test func someTurnOffAndOthersArrive() {
        let seen = (0..<600).map {
            Vehicle.traffic(seed: 3, time: Float($0) / 5, timing: .normal)
        }
        // Out along the cross street, and back in from it onto the avenue.
        #expect(seen.joined().contains { abs($0.position.x) > 30 })
        #expect(TrafficLane.all[4].place(distance: 90, turnsRight: true)?.position.x == -6.75)
        #expect(Set(seen.map(\.count)).count > 3)
    }

    @Test func weddingFountainsKeepToTheSides() {
        var simulation = Simulation(seed: 3, scene: .wedding, automatic: true)
        while simulation.time < 31 { simulation.advance() }
        #expect(!simulation.fountains.isEmpty)
        #expect(simulation.fountains.allSatisfy { abs($0.position.x) > 18 })
    }

    @Test func eachSceneHasItsNewResidents() {
        let farm = SceneLayout.layout(for: .farm)
        #expect(!farm.cattle.isEmpty && !farm.horses.isEmpty)
        #expect(farm.animals.contains { $0.species == .sheep })
        #expect(farm.animals.contains { $0.species == .duck })
        let snow = SceneLayout.layout(for: .snowfield)
        #expect(snow.animals.contains { $0.species == .rabbit })
        #expect(snow.animals.contains { $0.species == .fox })
        #expect(!SceneLayout.layout(for: .hanami).petalSources.isEmpty)
        #expect(SceneLayout.layout(for: .valentine).spinningHearts.count == 1)
    }
}
