import Foundation

extension URL {
    /// A new temporary movie file named for the current time.
    static func temporaryMovie() -> URL {
        let stamp = Date.now.formatted(
            .iso8601.year().month().day().time(includingFractionalSeconds: false)
                .dateTimeSeparator(.space).timeSeparator(.omitted)
        )
        return URL.temporaryDirectory.appending(path: "Celebrate \(stamp).mov")
    }
}
