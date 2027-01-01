import Testing
@testable import Celebrate

struct FrostingTests {
    @Test func everyLetterOfTheGreetingCanBePiped() {
        #expect("HappyBirthday".allSatisfy { FrostingLetter.all[$0] != nil })
        #expect(SceneLayout.layout(for: .birthday).sparkler != nil)
    }
}
