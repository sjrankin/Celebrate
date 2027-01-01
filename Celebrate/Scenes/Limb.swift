/// A straight piece of a trunk or branch.
struct Limb: Sendable {
    var start: SIMD3<Float>
    var end: SIMD3<Float>
    var width: Float
}
