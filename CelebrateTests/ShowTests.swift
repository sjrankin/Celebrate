import Foundation
import Testing
@testable import Celebrate

struct ShowTests {
    @Test func savedShowReadsBackUnchanged() throws {
        var show = Show(seed: 7, scene: .winter)
        show.duration = 120
        show.record(.launch(style: .ring, x: 1, z: -10), at: 3)
        show.record(.message("Happy New Year"), at: 40)
        #expect(try Show.decoded(from: show.encoded()) == show)
    }

    @Test func savedShowsAreIndentedText() throws {
        var show = Show(seed: 7)
        show.record(.message("Hello"), at: 3)
        let text = String(decoding: try show.encoded(), as: UTF8.self)
        #expect(text.split(separator: "\n").count > 5)
        #expect(text.contains("\n  \"events\""))
    }

    @Test func newerFilesAreRejected() throws {
        var show = Show(seed: 1)
        show.version = Show.currentVersion + 1
        let data = try show.encoded()
        #expect(throws: ShowError.self) { try Show.decoded(from: data) }
    }

    @Test func cameraMovesOnOneStepAreMerged() {
        var show = Show(seed: 1)
        show.record(.camera(CameraPose(yaw: 0.1)), at: 5)
        show.record(.camera(CameraPose(yaw: 0.2)), at: 5)
        #expect(show.events == [ShowEvent(step: 5, action: .camera(CameraPose(yaw: 0.2)))])
    }
}
