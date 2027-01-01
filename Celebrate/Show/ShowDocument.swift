import SwiftUI
import UniformTypeIdentifiers

/// Wraps a show for the system file save panel.
struct ShowDocument: FileDocument {
    static let readableContentTypes: [UTType] = [.celebrateShow]

    var show: Show

    init(show: Show) {
        self.show = show
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        show = try Show.decoded(from: data)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: try show.encoded())
    }
}
