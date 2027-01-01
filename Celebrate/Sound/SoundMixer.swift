/// Adds up the sounds in progress, for putting into a movie.
struct SoundMixer: Sendable {
    /// Samples of each channel that pass during one simulation step.
    static let samplesPerStep = Int(SoundBank.sampleRate) / Show.stepsPerSecond

    private var voices: [(samples: [Float], position: Int, gains: SIMD2<Float>)] = []

    mutating func play(_ cues: [SoundCue]) {
        for cue in cues {
            voices.append((SoundBank.shared.samples(for: cue), 0, cue.gains))
        }
    }

    /// The next `steps` worth of sound, as interleaved left and right samples.
    mutating func render(steps: Int) -> [Float] {
        let count = steps * Self.samplesPerStep
        var output = [Float](repeating: 0, count: count * 2)
        for index in voices.indices {
            let voice = voices[index]
            let length = min(count, voice.samples.count - voice.position)
            for offset in 0..<max(length, 0) {
                let value = voice.samples[voice.position + offset]
                output[offset * 2] += value * voice.gains.x
                output[offset * 2 + 1] += value * voice.gains.y
            }
            voices[index].position += count
        }
        voices.removeAll { $0.position >= $0.samples.count }
        // Round off the peaks when many shells burst together.
        return output.map { $0 / (1 + abs($0)) }
    }
}
