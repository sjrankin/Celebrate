import Metal

extension MTLCommandBuffer {
    /// Commits and suspends until the GPU has finished.
    @MainActor
    func submit() async {
        await withCheckedContinuation { continuation in
            addCompletedHandler { @Sendable _ in continuation.resume() }
            commit()
        }
    }
}
