import Foundation

extension Array where Element == Float {
    /// Synthesizes a shell going up: a thump of air up a mortar tube. Feeding the noise back
    /// upside down after half a cycle leaves only odd harmonics, which sounds hollow.
    static func launch(random: inout SeededGenerator) -> [Float] {
        let rate = Float(SoundBank.sampleRate)
        func smoothing(_ cutoff: Float) -> Float { 1 - exp(-2 * .pi * cutoff / rate) }
        var low: Float = 0
        var lower: Float = 0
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
        let gain = random.float(0.85...1.15) * 0.016 / Swift.max(power.squareRoot(), 0.0001)
        for index in result.indices {
            result[index] = Swift.max(-0.6, Swift.min(0.6, result[index] * gain))
        }
        return result
    }

    /// Synthesizes the shrill whistle some fireworks make on the way up.
    static func squeal(random: inout SeededGenerator) -> [Float] {
        let rate = Float(SoundBank.sampleRate)
        let seconds = random.float(1...1.4)
        let from = random.float(2_600...3_400)
        let to = from * random.float(0.6...0.75)
        let flutter = random.float(28...45)
        var phase: Float = 0
        var jitter: Float = 0
        var low: Float = 0
        return (0..<Int(rate * seconds)).map { index in
            let t = Float(index) / rate
            let progress = t / seconds
            // The pitch sags as it climbs, and never holds quite still.
            jitter += (random.float(-1...1) - jitter) * 0.004
            let pitch = (from + (to - from) * progress * progress)
                * (1 + 0.018 * sin(2 * .pi * flutter * t) + jitter * 0.25)
            phase = (phase + pitch / rate).truncatingRemainder(dividingBy: 1)
            let whistle = sin(2 * .pi * phase) + 0.2 * sin(6 * .pi * phase)
            let noise = random.float(-1...1)
            low += (noise - low) * 0.4
            let envelope = Swift.min(1, t / 0.12) * Swift.min(1, (1 - progress) * 5)
            return (whistle + (noise - low) * 0.3) * envelope * 0.07
        }
    }
}
