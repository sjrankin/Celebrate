/// The parts of a scene that move about, rebuilt every frame.
struct MovingContent {
    var instances: [MeshKind: [MeshInstance]] = [:]
    /// Shafts of light, drawn see-through.
    var beams: [MeshInstance] = []
    /// See-through figures, drawn in this order so that faces lie over bodies.
    var spectres: [(mesh: MeshKind, instances: [MeshInstance])] = []
    /// Other shapes of see-through light, which add to whatever is behind them.
    var glows: [MeshKind: [MeshInstance]] = [:]
    /// A shaft of light that lights what it falls on.
    var spot: SpotLight?
    var sprites: [Sprite] = []
    var lights: [PointLight] = []
}
