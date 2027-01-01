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

    @Test func aboutOneLaunchInTwentySqueals() {
        var simulation = Simulation(seed: 3, scene: .newYear, automatic: false)
        for _ in 0..<2_000 { simulation.addLaunchSound(x: 0, volume: 1) }
        let squeals = simulation.cues.count { $0.kind == .squeal }
        #expect((70...130).contains(squeals))
    }

    @Test func theSerpentComesAboutEveryFortySeconds() {
        var simulation = Simulation(seed: 3, scene: .newYear, automatic: true)
        var bursts: [Float] = []
        var known = Set<Float>()
        for _ in 0..<(200 * Show.stepsPerSecond) {
            simulation.advance()
            for rocket in simulation.rockets
            where rocket.style == .serpent && !known.contains(rocket.velocity.y) {
                known.insert(rocket.velocity.y)
                bursts.append(simulation.time)
            }
        }
        #expect((4...5).contains(bursts.count))
        #expect(zip(bursts, bursts.dropFirst()).allSatisfy { (35...48).contains($1 - $0) })
    }

    @Test func manySoundsTogetherDoNotClip() {
        var mixer = SoundMixer()
        mixer.play(Array(repeating: SoundCue(.burst, x: 0), count: 40))
        let output = mixer.render(steps: 30)
        #expect(output.count == 30 * SoundMixer.samplesPerStep * 2)
        #expect(output.allSatisfy { abs($0) < 1 })
    }
}
