import Foundation

extension Array where Element == Float {
    /// Synthesizes a distant liftoff: a deep roar that swells at ignition and fades as the
    /// rocket climbs away.
    static func rocket(random: inout SeededGenerator) -> [Float] {
        let rate = Float(SoundBank.sampleRate)
        let seconds: Float = 13
        var low: Float = 0
        var lower: Float = 0
        var flutter: Float = 0
        return (0..<Int(rate * seconds)).map { index in
            let t = Float(index) / rate
            // The pitch of the roar drops as the rocket gets farther off.
            let cutoff = 340 - 220 * Swift.min(1, Swift.max(0, t - 4) / 8)
            let k = 1 - exp(-2 * .pi * cutoff / rate)
            low += (random.float(-1...1) - low) * k
            lower += (low - lower) * k
            // Slow, uneven surges make it crackle like an engine and not hiss like wind.
            flutter += (random.float(-1...1) - flutter) * 0.0025
            let surge = 1 + Swift.max(-0.6, Swift.min(0.9, flutter * 22))
            let build = Swift.min(1, t / Swift.max(0.1, PadRocket.ignition))
            let away = Swift.min(1, Swift.max(0, (seconds - t) / 7))
            let roar = lower * surge * build * away * away * 1.5
            return Swift.max(-0.6, Swift.min(0.6, roar))
        }
    }
}
