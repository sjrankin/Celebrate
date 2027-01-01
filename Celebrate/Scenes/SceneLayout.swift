import simd

/// The fixed contents of a scene: its solids, lamps, and sky.
struct SceneLayout {
    var atmosphere: Atmosphere
    var instances: [MeshKind: [MeshInstance]] = [:]
    var lights: [PointLight] = []
    var hasWater = false
    var balloons: [Balloon] = []
    /// Where a rocket stands, in the scene that launches them.
    var pad: SIMD3<Float>?
    /// Where cows graze.
    var pasture: [SIMD3<Float>] = []
    /// Where ghosts haunt, and where eyes peer from the dark.
    var ghosts: [SIMD3<Float>] = []
    var eyes: [SIMD3<Float>] = []
    var random: SeededGenerator

    init(atmosphere: Atmosphere, seed: UInt64) {
        self.atmosphere = atmosphere
        random = SeededGenerator(seed: seed)
    }

    mutating func add(
        _ mesh: MeshKind, at position: SIMD3<Float>, size: SIMD3<Float>, color: SIMD3<Float>,
        turn: Float = 0, lean: Float = 0, material: Material = .matte
    ) {
        instances[mesh, default: []].append(MeshInstance(
            model: .placed(at: position, size: size, turn: turn, lean: lean),
            color: SIMD4(color, 1),
            options: [material.rawValue, 0, 0, 0]
        ))
    }

    static func layout(for kind: SceneKind) -> SceneLayout {
        switch kind {
        case .newYear: newYear()
        case .winter: winter()
        case .spring: spring()
        case .summer: summer()
        case .autumn: autumn()
        case .halloween: halloween()
        case .forest: forest()
        case .plain: plain()
        case .town: town()
        case .farm: farm()
        case .snowfield: snowfield()
        case .downtown: downtown()
        case .birthday: birthday()
        case .anniversary: anniversary()
        case .hanami: hanami()
        case .wedding: wedding()
        case .valentine: valentine()
        case .easter: easter()
        case .independenceDay: independenceDay()
        case .launchPad: launchPad()
        case .hauntedForest: hauntedForest()
        }
    }
}
