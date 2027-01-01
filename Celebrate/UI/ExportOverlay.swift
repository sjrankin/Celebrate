import SwiftUI

struct ExportOverlay: View {
    let progress: Double
    let cancel: () -> Void

    var body: some View {
        VStack {
            ProgressView("Making the video…", value: progress)
                .frame(maxWidth: 320)
            Button("Cancel", role: .cancel, action: cancel)
        }
        .padding()
        .background(.regularMaterial, in: .rect(cornerRadius: 12))
        .padding()
    }
}
