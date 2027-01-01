import CoreVideo
import Metal

/// Supplies pixel buffers that the GPU can draw into and the video encoder can read.
@MainActor
final class FramePool {
    private var pool: CVPixelBufferPool?
    private var cache: CVMetalTextureCache?

    init(device: MTLDevice) throws {
        let attributes: [CFString: Any] = [
            kCVPixelBufferPixelFormatTypeKey: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey: VideoWriter.width,
            kCVPixelBufferHeightKey: VideoWriter.height,
            kCVPixelBufferMetalCompatibilityKey: true,
            kCVPixelBufferIOSurfacePropertiesKey: [:] as [CFString: Any],
        ]
        CVPixelBufferPoolCreate(nil, nil, attributes as CFDictionary, &pool)
        CVMetalTextureCacheCreate(nil, nil, device, nil, &cache)
        guard pool != nil, cache != nil else { throw VideoError.cannotStart }
    }

    /// A buffer and the texture that draws into it. Keep `wrapper` alive until the GPU is done.
    func next() -> (buffer: CVPixelBuffer, wrapper: CVMetalTexture, texture: MTLTexture)? {
        guard let pool, let cache else { return nil }
        var buffer: CVPixelBuffer?
        CVPixelBufferPoolCreatePixelBuffer(nil, pool, &buffer)
        guard let buffer else { return nil }
        var wrapper: CVMetalTexture?
        CVMetalTextureCacheCreateTextureFromImage(
            nil, cache, buffer, nil, Renderer.outputFormat,
            VideoWriter.width, VideoWriter.height, 0, &wrapper
        )
        guard let wrapper, let texture = CVMetalTextureGetTexture(wrapper) else { return nil }
        return (buffer, wrapper, texture)
    }
}
