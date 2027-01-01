import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var model = StageModel()
    @State private var document: ShowDocument?
    @State private var isSaving = false
    @State private var isOpening = false

    var body: some View {
        @Bindable var model = model
        StageView(model: model)
            .ignoresSafeArea()
            .overlay {
                if let progress = model.exportProgress {
                    ExportOverlay(progress: progress) { model.cancelExport() }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                ControlBar(model: model, save: save) { isOpening = true }
                    .disabled(model.exportProgress != nil)
            }
            .preferredColorScheme(.dark)
            .fileExporter(
                isPresented: $isSaving, document: document, contentType: .celebrateShow,
                defaultFilename: "My Show"
            ) { result in
                if case .failure(let error) = result {
                    model.errorMessage = error.localizedDescription
                }
            }
            .fileImporter(
                isPresented: $isOpening, allowedContentTypes: [.celebrateShow]
            ) { result in
                switch result {
                case .success(let url): model.open(url)
                case .failure(let error): model.errorMessage = error.localizedDescription
                }
            }
            .fileMover(isPresented: $model.isMovingMovie, file: model.finishedMovie) { result in
                if case .failure(let error) = result {
                    model.errorMessage = error.localizedDescription
                }
            }
            .alert("Video saved to Photos", isPresented: $model.isShowingSavedNotice) {
                Button("OK") {}
            }
            .alert("Not saved to Photos", isPresented: Binding(
                get: { model.photoLibraryProblem != nil },
                set: { if !$0 { model.photoLibraryProblem = nil } }
            )) {
                Button("Save to Files") { model.isMovingMovie = true }
                Button("Discard", role: .destructive) {}
            } message: {
                Text(model.photoLibraryProblem ?? "")
            }
            .alert("Something went wrong", isPresented: Binding(
                get: { model.errorMessage != nil },
                set: { if !$0 { model.errorMessage = nil } }
            )) {
                Button("OK") {}
            } message: {
                Text(model.errorMessage ?? "")
            }
            .onOpenURL { model.open($0) }
    }

    private func save() {
        document = ShowDocument(show: model.session.currentShow)
        isSaving = true
    }
}
