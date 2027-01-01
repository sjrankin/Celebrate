/// Something on its way to the movie file.
enum MovieSample: Sendable {
    case picture(VideoFrame)
    /// Interleaved stereo, starting `start` samples into the movie.
    case sound([Float], start: Int)
}
