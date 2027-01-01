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
            // A thump of air up a mortar tube. Feeding the noise back upside down after half
            // a cycle leaves only odd harmonics, which is what makes a tube sound hollow.
            let pitch = random.float(150...260)
            let length = Int(rate * random.float(0.7...1.1))
            let ring = random.float(0.55...0.65)
            let brightness = random.float(600...1_100)
            let rise = random.float(0.1...0.35)
            var tube = [Float](repeating: 0, count: Int(rate / (2 * pitch)))
            var result: [Float] = (0..<length).map { index in
                let t = Float(index) / Float(length)
                let k = smoothing(brightness * (0.7 + t * 0.6))
                low += (random.float(-1...1) - low) * k
                let slot = index % tube.count
                let value = low - tube[slot] * ring
                tube[slot] = value
                lower += (value - lower) * smoothing(1_400)
                return lower * Swift.min(1, t / rise) * pow(1 - t, 1.5)
            }
            // Level them by loudness, then let each differ a little.
            let power = result.reduce(0) { $0 + $1 * $1 } / Float(length)
            let gain = random.float(0.85...1.15) * 0.011 / Swift.max(power.squareRoot(), 0.0001)
            for index in result.indices { result[index] *= gain }
            return result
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
                return (rumble + thump) * Swift.min(1, t / 0.008) * 0.55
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
