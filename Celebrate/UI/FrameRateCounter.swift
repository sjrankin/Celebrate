/// Counts frames and reports how many were drawn per second.
struct FrameRateCounter: Sendable {
    private var start: Double?
    private var frames = 0

    /// Notes a frame drawn at `time`, in seconds.
    /// - Returns: The new rate about once a second, otherwise `nil`.
    mutating func frame(at time: Double) -> Int? {
        guard let start else {
            start = time
            return nil
        }
        frames += 1
        let elapsed = time - start
        guard elapsed >= 1 else { return nil }
        let rate = Int((Double(frames) / elapsed).rounded())
        self.start = time
        frames = 0
        return rate
    }
}
