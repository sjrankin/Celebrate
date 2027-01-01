import CoreVideo

/// A finished picture on its way to the movie file.
///
/// Unchecked because `CVPixelBuffer` is not marked `Sendable`; each buffer is written by the GPU
/// once and only read after that work has completed.
struct VideoFrame: @unchecked Sendable {
    let buffer: CVPixelBuffer
    /// Position in the movie, in simulation steps.
    let step: Int
}
