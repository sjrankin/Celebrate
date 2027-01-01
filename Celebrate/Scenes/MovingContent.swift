/// The parts of a scene that move about, rebuilt every frame.
struct MovingContent {
    var instances: [MeshKind: [MeshInstance]] = [:]
    /// Shafts of light, drawn see-through.
    var beams: [MeshInstance] = []
    var sprites: [Sprite] = []
    var lights: [PointLight] = []
}
