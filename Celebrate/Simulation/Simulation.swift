import Foundation

/// The moving parts of a show, advanced in fixed steps so that a replay matches the original.
struct Simulation: Sendable {
    static let timeStep = 1 / Float(Show.stepsPerSecond)
    static let sparkLimit = 30_000
    static let gravity: Float = 9

    private(set) var step = 0
    let seed: UInt64
    var scene: SceneKind
    var automatic: Bool
    var sparks: [Spark] = []
    var rockets: [Rocket] = []
    var embers: [Ember] = []
    var flashes: [Flash] = []
    var random: SeededGenerator
    /// Sounds asked for since they were last taken.
    var cues: [SoundCue] = []
    var launchCount = 0
    /// Width over height of the view the show is being watched in.
    var viewAspect: Float = 16 / 9
    /// Step from which the next automatic launch is a serpent: about every forty seconds.
    var nextSerpent = 40 * Show.stepsPerSecond
    var fountains: [Fountain] = []
    var pinwheels: [Pinwheel] = []
    /// Step at which the next ground fountains are lit.
    var nextFountains = 30 * Show.stepsPerSecond
    /// How often the scene's own events happen.
    var timing = EventTiming.normal
    private(set) var camera = CameraPose()
    private var cameraGoal = CameraPose()
    private var nextAutomaticLaunch = 30

    var time: Float { Float(step) * Self.timeStep }

    init(seed: UInt64, scene: SceneKind, automatic: Bool) {
        self.seed = seed
        random = SeededGenerator(seed: seed)
        self.scene = scene
        self.automatic = automatic
    }

    init(show: Show) {
        self.init(seed: show.seed, scene: show.scene, automatic: show.automatic)
    }

    mutating func apply(_ action: ShowAction) {
        switch action {
        case .changeScene(let newScene):
            scene = newScene
        case .launch(let style, let x, let z):
            launch(style: style, x: x, z: z)
        case .message(let text):
            spell(text)
        case .automatic(let isOn):
            automatic = isOn
            nextAutomaticLaunch = step + 15
        case .quickEvents(let isOn):
            // Events are counted afresh from now, so none starts halfway through.
            timing = isOn ? .quick : .normal
            timing.since = time
        case .viewShape(let aspect):
            viewAspect = aspect
        case .camera(let pose):
            cameraGoal = pose.clamped()
        }
    }

    /// Advances the show by one time step.
    mutating func advance() {
        let dt = Self.timeStep
        launchAutomatically()
        moveRockets(dt)
        moveSparks(dt)
        moveEmbers(dt)
        lightFountains()
        moveFountains(dt)
        movePinwheels(dt)
        if scene == .launchPad {
            cues += PadRocket.sounds(
                seed: seed, from: time, to: time + dt, pad: SceneLayout.launchPadPosition,
                timing: timing
            )
            cues += SaucerVisit.sounds(
                seed: seed, from: time, to: time + dt, pasture: SceneLayout.launchPadPasture,
                timing: timing
            )
        }

        for index in flashes.indices { flashes[index].intensity *= 0.95 }
        flashes.removeAll { $0.intensity < 0.02 }

        let ease: Float = 0.12
        camera.yaw += (cameraGoal.yaw - camera.yaw) * ease
        camera.pitch += (cameraGoal.pitch - camera.pitch) * ease
        camera.distance += (cameraGoal.distance - camera.distance) * ease

        step += 1
    }

    private mutating func launchAutomatically() {
        guard automatic, step >= nextAutomaticLaunch else { return }
        // Hold fire while a message is up so that it can be read.
        let isWriting = embers.contains(where: \.isShowing)
            || rockets.contains { $0.message != nil }
        guard !isWriting else { return }
        var style = FireworkStyle.common.randomElement(using: &random) ?? .peony
        if step >= nextSerpent {
            style = .serpent
            nextSerpent = step + Int(random.float(36...44)) * Show.stepsPerSecond
        }
        let x = random.float(-26...26)
        let z = random.float(-30 ... -8)
        launch(style: style, x: x, z: z)
        nextAutomaticLaunch = step + Int(random.float(20...75))
    }

    mutating func add(_ spark: Spark) {
        guard sparks.count < Self.sparkLimit else { return }
        sparks.append(spark)
    }
}
