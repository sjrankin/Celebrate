import Foundation

enum VideoError: LocalizedError {
    case cannotStart
    case empty

    var errorDescription: String? {
        switch self {
        case .cannotStart: "The video could not be created."
        case .empty: "There is nothing to put in the video yet."
        }
    }
}
