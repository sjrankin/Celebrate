import Foundation
import Observation

/// The show on screen: either being performed live or replayed from a file.
@MainActor
@Observable
final class ShowSession {
    static let messageLimit = 60

    private(set) var scene: SceneKind = .newYear
    private(set) var isAutomatic = true
    private(set) var hasQuickEvents = false
    private(set) var isReplaying = false
    /// Whole seconds into the show, for display.
    private(set) var seconds = 0

    @ObservationIgnored private(set) var simulation: Simulation
    @ObservationIgnored private var show: Show
    @ObservationIgnored private var nextEvent = 0
    @ObservationIgnored private var leftover: Float = 0
    @ObservationIgnored private(set) var cameraGoal = CameraPose()
    @ObservationIgnored private var viewAspect: Float?
    /// Where the stretch now being recorded began, while recording.
    @ObservationIgnored private var takeStart: Int?
    @ObservationIgnored private var takes: [Take] = []

    init(seed: UInt64 = .random(in: .min ... .max)) {
        let show = Show(seed: seed)
        self.show = show
        simulation = Simulation(show: show)
    }

    /// The show so far, or the whole show when replaying one.
    var currentShow: Show {
        var result = show
        if !isReplaying { result.duration = simulation.step }
        return result
    }

    /// Width over height of the screen here, whatever a replayed show was made on.
    var screenAspect: Float { viewAspect ?? simulation.viewAspect }

    /// Begins noting what goes on, to be made into a video afterward. Nothing is drawn
    /// or encoded meanwhile, so recording costs the screen nothing.
    func startRecording() {
        takes = []
        takeStart = simulation.step
    }

    /// Ends the recording and hands over what is to go into the video.
    func stopRecording() -> [Take] {
        closeTake()
        takeStart = nil
        defer { takes = [] }
        return takes
    }

    private func closeTake() {
        guard let takeStart, simulation.step > takeStart else { return }
        var recorded = show
        recorded.duration = simulation.step
        takes.append(Take(show: recorded, start: takeStart))
    }

    /// Hands over the sounds asked for since the last call.
    func takeCues() -> [SoundCue] {
        defer { simulation.cues.removeAll() }
        return simulation.cues
    }

    /// Does something now and remembers it. Ignored while replaying.
    func perform(_ action: ShowAction) {
        guard !isReplaying else { return }
        if case .camera(let pose) = action { cameraGoal = pose.clamped() }
        show.record(action, at: simulation.step)
        simulation.apply(action)
        refresh()
    }

    /// Tells the show what shape of view it is being watched in.
    func setViewAspect(_ aspect: Float) {
        guard aspect.isFinite, aspect > 0 else { return }
        viewAspect = aspect
        recordViewShape()
    }

    private func recordViewShape() {
        // Small changes, as while a window is being resized, are not worth remembering.
        guard let viewAspect, abs(viewAspect - simulation.viewAspect) > 0.05 else { return }
        perform(.viewShape(aspect: viewAspect))
    }

    /// Starts an empty show with the current scene.
    func startOver(seed: UInt64 = .random(in: .min ... .max)) {
        let wasQuick = hasQuickEvents
        begin(Show(seed: seed, scene: scene, automatic: isAutomatic), replaying: false)
        // The debugging switch stays on from one show to the next.
        if wasQuick { perform(.quickEvents(true)) }
        recordViewShape()
    }

    /// Plays a saved show from the beginning.
    func replay(_ saved: Show) {
        begin(saved, replaying: true)
    }

    /// Leaves a replay and carries on live from this moment.
    func takeOver() {
        guard isReplaying else { return }
        show.events.removeLast(show.events.count - nextEvent)
        isReplaying = false
        recordViewShape()
    }

    /// Runs as many whole time steps as fit in the elapsed real time.
    /// - Returns: The number of steps taken.
    @discardableResult
    func elapse(_ interval: Float) -> Int {
        // After a stall, drop time rather than racing to catch up.
        leftover = min(leftover + interval, 0.1)
        var count = 0
        while leftover >= Simulation.timeStep * 0.9 {
            leftover -= Simulation.timeStep
            advance()
            count += 1
        }
        return count
    }

    /// Runs one time step.
    func advance() {
        if isReplaying {
            while nextEvent < show.events.count, show.events[nextEvent].step <= simulation.step {
                let action = show.events[nextEvent].action
                if case .camera(let pose) = action { cameraGoal = pose.clamped() }
                simulation.apply(action)
                nextEvent += 1
            }
            if simulation.step >= show.duration { takeOver() }
        }
        simulation.advance()
        refresh()
    }

    private func begin(_ newShow: Show, replaying: Bool) {
        // A recording carries on into the new show.
        closeTake()
        if takeStart != nil { takeStart = 0 }
        show = newShow
        simulation = Simulation(show: newShow)
        nextEvent = 0
        leftover = 0
        cameraGoal = CameraPose()
        isReplaying = replaying
        refresh()
    }

    /// Publishes values only when they change, to avoid redrawing controls every frame.
    private func refresh() {
        if scene != simulation.scene { scene = simulation.scene }
        if isAutomatic != simulation.automatic { isAutomatic = simulation.automatic }
        let isQuick = simulation.timing.rocketInterval == EventTiming.quick.rocketInterval
        if hasQuickEvents != isQuick { hasQuickEvents = isQuick }
        let now = simulation.step / Show.stepsPerSecond
        if seconds != now { seconds = now }
    }
}
