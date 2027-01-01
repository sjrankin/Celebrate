import Testing
@testable import Celebrate

struct HauntedForestTests {
    @Test func eyesPeerFromTheGapsBetweenTrees() {
        let scene = SceneLayout.layout(for: .hauntedForest)
        #expect(scene.eyes.count == 8)
        #expect(scene.eyes.allSatisfy { scene.isClearOfTrees($0) })
    }

    @Test func eyesOnATrunkAreRejected() throws {
        let scene = SceneLayout.layout(for: .hauntedForest)
        let trunk = try #require(scene.limbs.first)
        let middle = (trunk.start + trunk.end) / 2
        #expect(!scene.isClearOfTrees(middle + [0, 0, 1]))
    }
}
