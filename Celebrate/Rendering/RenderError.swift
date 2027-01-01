import Foundation

enum RenderError: LocalizedError {
    case unavailable

    var errorDescription: String? {
        "The graphics processor could not be set up."
    }
}
