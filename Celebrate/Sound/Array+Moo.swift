import Foundation

extension Array where Element == Float {
    /// Synthesizes a cow: a low buzzing voice that opens from "m" into "oo".
    static func moo(random: inout SeededGenerator) -> [Float] {
        let rate = Float(SoundBank.sampleRate)
        let pitch = random.float(105...145)
        let length = Int(rate * random.float(1.1...1.6))
        var phase: Float = 0
        var low: Float = 0
        var lower: Float = 0
        return (0..<length).map { index in
            let t = Float(index) / Float(length)
            // The voice rises a little, then sags, with a slight waver.
            let bend = 1 + 0.18 * sin(t * .pi) - 0.15 * t + 0.012 * sin(t * 34)
            phase = (phase + pitch * bend / rate).truncatingRemainder(dividingBy: 1)
            let buzz = phase * 2 - 1
            // Muffled while the mouth is closed, brighter once it opens.
            let cutoff: Float = 220 + 520 * Swift.min(1, Swift.max(0, (t - 0.12) * 5))
            let k = 1 - exp(-2 * .pi * cutoff / rate)
            low += (buzz - low) * k
            lower += (low - lower) * k
            let envelope = Swift.min(1, t * 9) * Swift.min(1, (1 - t) * 4)
            return lower * envelope * 0.22
        }
    }
}
