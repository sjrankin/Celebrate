import Foundation

enum VideoError: LocalizedError {
    case cannotStart
    case empty
    case photosNotAllowed

    var errorDescription: String? {
        switch self {
        case .cannotStart: "The video could not be created."
        case .empty: "There is nothing to put in the video yet."
        case .photosNotAllowed:
            "Celebrate isn't allowed to add to Photos. You can allow it in Settings."
        }
    }
}
