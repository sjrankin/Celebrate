import AVFoundation

/// Plays firework sounds through the speakers as the show runs.
@MainActor
final class SoundPlayer {
    private let engine = AVAudioEngine()
    private var players: [AVAudioPlayerNode] = []
    private var next = 0
    private let format: AVAudioFormat?

    init() {
        format = AVAudioFormat(standardFormatWithSampleRate: SoundBank.sampleRate, channels: 2)
        guard let format else { return }
        #if os(iOS)
        // Ambient sound respects the silent switch and does not stop the user's music.
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        #endif
        for _ in 0..<32 {
            let player = AVAudioPlayerNode()
            engine.attach(player)
            engine.connect(player, to: engine.mainMixerNode, format: format)
            players.append(player)
        }
    }

    func play(_ cues: [SoundCue]) {
        guard !cues.isEmpty, !players.isEmpty else { return }
        // Sound is a nicety: if there is no audio device, the show carries on silently.
        if !engine.isRunning {
            do { try engine.start() } catch { return }
        }
        for cue in cues {
            guard let buffer = buffer(for: cue) else { continue }
            let player = players[next]
            next = (next + 1) % players.count
            player.scheduleBuffer(buffer, at: nil, options: .interrupts)
            player.play()
        }
    }

    private func buffer(for cue: SoundCue) -> AVAudioPCMBuffer? {
        let samples = SoundBank.shared.samples(for: cue)
        guard let format,
              let buffer = AVAudioPCMBuffer(
                pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count)
              ),
              let channels = buffer.floatChannelData
        else { return nil }
        buffer.frameLength = buffer.frameCapacity
        let gains = cue.gains
        for (index, value) in samples.enumerated() {
            channels[0][index] = value * gains.x
            channels[1][index] = value * gains.y
        }
        return buffer
    }
}
