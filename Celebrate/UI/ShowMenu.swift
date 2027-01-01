import SwiftUI

/// File and video commands.
struct ShowMenu: View {
    let model: StageModel
    let save: () -> Void
    let open: () -> Void

    var body: some View {
        Menu("Show", systemImage: "film.stack") {
            Button("New Show", systemImage: "doc.badge.plus") { model.session.startOver() }
            Button("Open and Replay…", systemImage: "folder", action: open)
            Button("Save Show…", systemImage: "square.and.arrow.down", action: save)
            Button("Replay from Start", systemImage: "arrow.counterclockwise") {
                model.session.replay(model.session.currentShow)
            }
            Divider()
            Button("Export Show as Video…", systemImage: "video.badge.plus") {
                model.exportVideo()
            }
            .disabled(model.isRecording)
        }
        .fixedSize()
    }
}
