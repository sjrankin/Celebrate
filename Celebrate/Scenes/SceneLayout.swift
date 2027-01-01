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
    /// Where cows and horses wander where no saucer troubles them.
    var cattle: [SIMD3<Float>] = []
    var horses: [SIMD3<Float>] = []
    /// Smaller creatures going about their business.
    var animals: [Animal] = []
    /// Whether cars and buses drive here.
    var hasTraffic = false
    /// The tip of a radio mast.
    var mast: SIMD3<Float>?
    /// The foot of a lighthouse.
    var lighthouse: SIMD3<Float>?
    var cryptid: Cryptid?
    var birds: [Bird] = []
    /// People dancing or standing about at a festival.
    var dancers: [Dancer] = []
    /// The middle of a dragon's ring, the axle of a big wheel, and the top of a maypole.
    var dragon: SIMD3<Float>?
    var bigWheel: SIMD3<Float>?
    var maypole: SIMD3<Float>?
    /// Where clouds of colored powder burst, incense burns, and lanterns float.
    var powderSpots: [SIMD3<Float>] = []
    var incense: [SIMD3<Float>] = []
    var floatingLanterns: [SIMD3<Float>] = []
    /// What cats must walk round.
    var obstacles: [Obstacle] = []
    /// The burning tip of a standing sparkler.
    var sparkler: SIMD3<Float>?
    /// The axle of a windmill's wheel.
    var windmillHub: SIMD3<Float>?
    var picnickers: [Picnicker] = []
    var hasPlayingChildren = false
    /// Whether drummers and fifers march here.
    var hasParade = false
    /// Whether the rabbits here leave eggs behind them.
    var dropsEggs = false
    /// Snow heaped on the ground, which creatures walk over and not through.
    var drifts: [Drift] = []
    /// The undersides of blossom crowns, from which petals fall.
    var petalSources: [SIMD3<Float>] = []
    /// Hearts that turn on the spot.
    var spinningHearts: [SpinningHeart] = []
    /// Where something looks out from a window.
    var watcher: SIMD3<Float>?
    /// Where ghosts haunt, and where eyes peer from the dark.
    var ghosts: [SIMD3<Float>] = []
    var eyes: [SIMD3<Float>] = []
    /// The trunks and branches that eyes must not sit on.
    var limbs: [Limb] = []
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
        var scene = contents(of: kind)
        scene.planCatRounds()
        return scene
    }

    private static func contents(of kind: SceneKind) -> SceneLayout {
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
        case .chineseNewYear: chineseNewYear()
        case .holi: holi()
        case .passover: passover()
        case .oktoberfest: oktoberfest()
        case .kwanzaa: kwanzaa()
        case .ghostFestival: ghostFestival()
        case .obon: obon()
        case .boxingDay: boxingDay()
        case .winterSolstice: winterSolstice()
        case .mayDay: mayDay()
        case .stPatricksDay: stPatricksDay()
        }
    }
}
