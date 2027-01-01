import Metal

/// Records what is on stage, one movie frame per simulation step drawn.
@MainActor
final class MovieRecorder {
    private let pool: FramePool
    private let samples: AsyncStream<MovieSample>.Continuation
    private var mixer = SoundMixer()
    /// Pictures drawn but not yet written; limited so a slow encoder cannot fill memory.
    private var backlog = 0
    private var writing: Task<URL, Error>
    private var lastStep: Int
    private var movieStep = -1

    init(device: MTLDevice, firstStep: Int) throws {
        pool = try FramePool(device: device)
        let writer = try VideoWriter(url: .temporaryMovie())
        let (stream, continuation) = AsyncStream.makeStream(of: MovieSample.self)
        samples = continuation
        lastStep = firstStep - 1
        // Assigned twice because the task needs `self`, which must be complete first.
        writing = Task { throw VideoError.empty }
        writing = Task { [weak self] in
            for await sample in stream {
                try await writer.append(sample)
                if case .picture = sample { self?.backlog -= 1 }
            }
            return try await writer.finish()
        }
    }

    /// Draws the simulation into the movie if it has moved on since the last frame.
    func capture(_ simulation: Simulation, cues: [SoundCue], with renderer: Renderer) {
        mixer.play(cues)
        guard simulation.step != lastStep else { return }
        // Starting over or replaying winds the show back; the movie still runs forward.
        let elapsed = simulation.step > lastStep ? simulation.step - lastStep : 1
        movieStep += elapsed
        lastStep = simulation.step
        // Sound is kept whole even when a picture has to be skipped.
        samples.yield(.sound(mixer.render(steps: elapsed),
                             start: (movieStep - elapsed + 1) * SoundMixer.samplesPerStep))
        guard backlog < 8,
              let target = pool.next(),
              let commands = renderer.queue.makeCommandBuffer()
        else { return }
        backlog += 1
        renderer.draw(simulation, into: target.texture, using: commands)
        let frame = VideoFrame(buffer: target.buffer, step: movieStep)
        nonisolated(unsafe) let wrapper = target.wrapper
        commands.addCompletedHandler { @Sendable [samples] _ in
            _ = wrapper
            samples.yield(.picture(frame))
        }
        commands.commit()
    }

    /// Stops recording and returns the finished movie.
    func finish(on queue: MTLCommandQueue) async throws -> URL {
        // Wait for frames already sent to the GPU before closing the stream.
        if let fence = queue.makeCommandBuffer() {
            await fence.submit()
        }
        samples.finish()
        return try await writing.value
    }
}
