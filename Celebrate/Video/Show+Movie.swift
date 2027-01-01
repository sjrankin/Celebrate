import Foundation

extension Show {
    /// Replays the whole show off screen into a movie, independent of what is on stage.
    @MainActor
    func renderMovie(
        with renderer: Renderer, progress: (Double) -> Void
    ) async throws -> URL {
        guard duration > 0 else { throw VideoError.empty }
        let pool = try FramePool(device: renderer.device)
        let writer = try VideoWriter(url: .temporaryMovie())
        let session = ShowSession(seed: seed)
        session.replay(self)
        var mixer = SoundMixer()

        do {
            for step in 0..<duration {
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
                    mixer.render(steps: 1), start: step * SoundMixer.samplesPerStep
                ))
                try await writer.append(.picture(VideoFrame(buffer: target.buffer, step: step)))
                if step.isMultiple(of: 15) {
                    progress(Double(step) / Double(duration))
                    await Task.yield()
                }
            }
            return try await writer.finish()
        } catch {
            await writer.cancel()
            throw error
        }
    }
}
