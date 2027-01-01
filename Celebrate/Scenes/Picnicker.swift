import simd

/// Someone sitting on a picnic mat, eating a rice ball, drinking sake, or looking up at
/// the sky.
struct Picnicker: Sendable {
    enum Activity: CaseIterable, Sendable {
        case eating, drinking, gazing
    }

    var position: SIMD3<Float>
    /// Turns the way they face (+x).
    var turn: Float
    var coat: SIMD3<Float>
    var activity: Activity
}
