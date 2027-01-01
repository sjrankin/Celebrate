import Foundation

extension Show {
    /// Replays the whole show off screen into a movie, independent of what is on stage.
    @MainActor
    func renderMovie(
        with renderer: Renderer, size: VideoSize = .landscape, progress: (Double) -> Void
    ) async throws -> URL {
        try await [Take(show: self)].renderMovie(
            with: renderer, size: size, progress: progress
        )
    }
}
