import Testing
import simd
@testable import Celebrate

struct FestivalTests {
    @Test(arguments: SceneKind.allCases)
    func everySceneStaysWithinItsLamps(kind: SceneKind) {
        let scene = SceneLayout.layout(for: kind)
        #expect(!scene.instances.isEmpty)
        // Room is left for the lamps of fireworks and moving things.
        #expect(scene.lights.count <= 16)
        #expect(!kind.title.isEmpty)
    }

    @Test func dancersGoRoundTheirRingsWithoutLeaping() {
        for kind in [SceneKind.holi, .obon, .mayDay, .boxingDay] {
            for dancer in SceneLayout.layout(for: kind).dancers where dancer.radius > 0 {
                let first = dancer.place(at: 10).position
                #expect(abs(distance(first, dancer.center) - dancer.radius) < 0.01)
                #expect(distance(dancer.place(at: 10.05).position, first) < 0.3)
            }
        }
    }
}
