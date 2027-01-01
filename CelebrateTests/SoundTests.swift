import Testing
@testable import Celebrate

struct SoundTests {
    @Test func everySoundIsAudibleButSoft() {
        for kind in SoundKind.allCases {
            let samples = SoundBank.shared.samples(for: SoundCue(kind, x: 0))
            let peak = samples.map(abs).max() ?? 0
            #expect(peak > 0.015)
            #expect(peak < 0.8)
        }
    }

    @Test func aLaunchAndItsBurstAskForSounds() {
        var simulation = Simulation(seed: 3, scene: .newYear, automatic: false)
        simulation.apply(.launch(style: .crackle, x: 0, z: -10))
        for _ in 0..<120 { simulation.advance() }
        #expect(simulation.cues.map(\.kind) == [.launch, .burst, .crackle])
    }

    @Test func eachLaunchSoundsDifferentFromTheOneBefore() {
        var simulation = Simulation(seed: 3, scene: .newYear, automatic: false)
        for _ in 0..<20 { simulation.apply(.launch(style: .peony, x: 0, z: -10)) }
        let sounds = simulation.cues.map { SoundBank.shared.samples(for: $0) }
        #expect(zip(sounds, sounds.dropFirst()).allSatisfy { $0 != $1 })
    }

    @Test func manySoundsTogetherDoNotClip() {
        var mixer = SoundMixer()
        mixer.play(Array(repeating: SoundCue(.burst, x: 0), count: 40))
        let output = mixer.render(steps: 30)
        #expect(output.count == 30 * SoundMixer.samplesPerStep * 2)
        #expect(output.allSatisfy { abs($0) < 1 })
    }
}
