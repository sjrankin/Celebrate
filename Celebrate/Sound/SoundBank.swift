import Foundation

/// The show's sounds, synthesized so that no audio files are needed.
struct SoundBank: Sendable {
    static let sampleRate = 48_000.0
    /// Launches come one after another, so they need more variety than bursts.
    static func variants(of kind: SoundKind) -> Int {
        switch kind {
        case .launch: 11
        case .moo: 5
        case .saucer: 4
        case .rocket: 2
        case .squeal: 5
        case .burst, .crackle: 3
        }
    }

    private let recordings: [SoundKind: [[Float]]]

    static let shared = SoundBank()

    private init() {
        var random = SeededGenerator(seed: 21)
        var made: [SoundKind: [[Float]]] = [:]
        for kind in SoundKind.allCases {
            made[kind] = (0..<Self.variants(of: kind)).map { _ in
                [Float].firework(kind, random: &random)
            }
        }
        recordings = made
    }

    /// Mono samples for a cue.
    func samples(for cue: SoundCue) -> [Float] {
        recordings[cue.kind]?[cue.variant % Self.variants(of: cue.kind)] ?? []
    }
}
