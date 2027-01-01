import Foundation

/// SplitMix64: a small random number generator that repeats exactly for a given seed.
struct SeededGenerator: RandomNumberGenerator, Sendable {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    mutating func float(_ range: ClosedRange<Float>) -> Float {
        Float.random(in: range, using: &self)
    }

    /// A random direction on the unit sphere.
    mutating func direction() -> SIMD3<Float> {
        let y = float(-1...1)
        let angle = float(0...(2 * .pi))
        let r = (1 - y * y).squareRoot()
        return SIMD3(r * cos(angle), y, r * sin(angle))
    }
}
