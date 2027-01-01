import Foundation

extension Array where Element == Float {
    /// Synthesizes the flying saucer of a 1950s picture: a wavering theremin tone with a
    /// second, beating one above it.
    static func saucer(random: inout SeededGenerator) -> [Float] {
        let rate = Float(SoundBank.sampleRate)
        let seconds: Float = 4
        let pitch = random.float(520...780)
        let swoop = random.float(0.35...0.8)
        let wobble = random.float(5.5...8)
        let depth = random.float(0.07...0.16)
        var phase: Float = 0
        var echo: Float = 0
        return (0..<Int(rate * seconds)).map { index in
            let t = Float(index) / rate
            let slide = 1 + 0.35 * sin(2 * .pi * swoop * t)
            let frequency = pitch * slide * (1 + depth * sin(2 * .pi * wobble * t))
            phase += frequency / rate
            echo += frequency * 1.51 / rate
            phase.formTruncatingRemainder(dividingBy: 1)
            echo.formTruncatingRemainder(dividingBy: 1)
            let tone = sin(2 * .pi * phase) + 0.4 * sin(2 * .pi * echo)
            // Each stretch fades into the next.
            let envelope = Swift.min(1, t / 0.5) * Swift.min(1, (seconds - t) / 0.5)
            return tone * envelope * 0.05
        }
    }
}
