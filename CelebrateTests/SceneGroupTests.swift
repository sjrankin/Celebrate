import Testing
@testable import Celebrate

struct SceneGroupTests {
    @Test func everySceneIsInExactlyOneGroup() {
        let listed = SceneGroup.allCases.flatMap(\.scenes)
        #expect(listed.count == SceneKind.allCases.count)
        #expect(Set(listed) == Set(SceneKind.allCases))
    }
}
