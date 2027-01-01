/// The light a burst throws on the scene.
struct Flash: Sendable {
    var position: SIMD3<Float>
    var color: SIMD3<Float>
    var intensity: Float
}
