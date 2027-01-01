/// A sound the show asks for.
struct SoundCue: Equatable, Sendable {
    var kind: SoundKind
    /// -1 is far left, 1 is far right.
    var pan: Float
    var volume: Float
    /// Picks among recordings, so that neighboring fireworks do not sound identical.
    var variant: Int

    init(_ kind: SoundKind, x: Float, volume: Float = 1, variant: Int? = nil) {
        self.kind = kind
        pan = min(max(x / 30, -0.8), 0.8)
        self.volume = volume
        self.variant = variant ?? Int((abs(pan) * 97).rounded())
    }

    /// Loudness of the left and right channels.
    var gains: SIMD2<Float> {
        SIMD2(min(1, 1 - pan), min(1, 1 + pan)) * volume
    }
}
