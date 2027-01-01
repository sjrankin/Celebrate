extension PadRocket {
    /// The roar of a launch, if one begins between `start` and `end`.
    static func sounds(
        seed: UInt64, from start: Float, to end: Float, pad: SIMD3<Float>,
        timing: EventTiming = .normal
    ) -> [SoundCue] {
        guard let launch = latest(seed: seed, time: end, timing: timing),
              (start..<end).contains(launch.start)
        else { return [] }
        return [SoundCue(.rocket, x: pad.x, variant: Int(launch.start))]
    }
}
