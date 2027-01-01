import Foundation

enum ShowError: LocalizedError {
    case newerVersion

    var errorDescription: String? {
        switch self {
        case .newerVersion: "This show was saved by a newer version of Celebrate."
        }
    }
}
