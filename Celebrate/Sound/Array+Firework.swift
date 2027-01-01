import Foundation

extension Array where Element == Float {
    /// Synthesizes one soft, muffled firework sound at `SoundBank.sampleRate`.
    static func firework(_ kind: SoundKind, random: inout SeededGenerator) -> [Float] {
        let rate = Float(SoundBank.sampleRate)
        /// How far a one-pole low-pass filter moves toward its input each sample.
        func smoothing(_ cutoff: Float) -> Float { 1 - exp(-2 * .pi * cutoff / rate) }
        var low: Float = 0
        var lower: Float = 0

        switch kind {
        case .launch:
            return launch(random: &random)
        case .squeal:
            return squeal(random: &random)
        case .burst:
            let pitch = random.float(46...62)
            let cutoff = random.float(260...420)
            return (0..<Int(rate * 1.8)).map { index in
                let t = Float(index) / rate
                let k = smoothing(cutoff)
                low += (random.float(-1...1) - low) * k
                lower += (low - lower) * k
                let rumble = lower * exp(-t * 3) * 2.4
                let thump = sin(2 * .pi * pitch * t) * exp(-t * 7) * 0.5
                // A few milliseconds of attack keep it from clicking.
                return (rumble + thump) * Swift.min(1, t / 0.008) * 0.35
            }
        case .moo:
            return moo(random: &random)
        case .saucer:
            return saucer(random: &random)
        case .rocket:
            return rocket(random: &random)
        case .crackle:
            var result = [Float](repeating: 0, count: Int(rate * 2))
            for _ in 0..<90 {
                let start = Int(rate * random.float(0.8...1.85))
                let loudness = random.float(0.04...0.16)
                for offset in 0..<220 where start + offset < result.count {
                    result[start + offset] += random.float(-1...1)
                        * loudness * exp(-Float(offset) / 45)
                }
            }
            let k = smoothing(2_500)
            return result.map {
                low += ($0 - low) * k
                return low
            }
        }
    }
}
