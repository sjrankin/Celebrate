import Foundation

/// Making a movie by running shows again off screen. Every step gets its frame, however
/// long the frame takes to draw, so the movie never stutters.
extension Array where Element == Take {
    @MainActor
    func renderMovie(
        with renderer: Renderer, size: VideoSize, progress: (Double) -> Void
    ) async throws -> URL {
        let total = reduce(0) { $0 + $1.length }
        guard total > 0 else { throw VideoError.empty }
        let pool = try FramePool(device: renderer.device, size: size)
        let writer = try VideoWriter(url: .temporaryMovie(), size: size)
        var mixer = SoundMixer()
        var frame = 0

        do {
            for take in self where take.length > 0 {
                let session = ShowSession(seed: take.show.seed)
                session.replay(take.show)
                // Catch up with where recording began, without drawing.
                for step in 0..<take.start {
                    session.advance()
                    _ = session.takeCues()
                    if step.isMultiple(of: 600) {
                        try Task.checkCancellation()
                        await Task.yield()
                    }
                }
                for _ in 0..<take.length {
                    try Task.checkCancellation()
                    session.advance()
                    mixer.play(session.takeCues())
                    guard let target = pool.next(),
                          let commands = renderer.queue.makeCommandBuffer()
                    else { throw VideoError.cannotStart }
                    renderer.draw(session.simulation, into: target.texture, using: commands)
                    await commands.submit()
                    withExtendedLifetime(target.wrapper) {}
                    try await writer.append(.sound(
                        mixer.render(steps: 1), start: frame * SoundMixer.samplesPerStep
                    ))
                    try await writer.append(
                        .picture(VideoFrame(buffer: target.buffer, step: frame))
                    )
                    if frame.isMultiple(of: 15) {
                        progress(Double(frame) / Double(total))
                        await Task.yield()
                    }
                    frame += 1
                }
            }
            return try await writer.finish()
        } catch {
            await writer.cancel()
            throw error
        }
    }
}
