import Foundation
import Metal
import Observation
import QuartzCore

/// Connects the show, the renderer, and video output to the controls.
@MainActor
@Observable
final class StageModel {
    let session = ShowSession()
    private(set) var isRecording = false
    /// Fraction complete while a whole show is being rendered to video.
    private(set) var exportProgress: Double?
    /// A movie waiting to be saved somewhere.
    var finishedMovie: URL?
    var isMovingMovie = false
    var errorMessage: String?
    /// Frames drawn on screen per second. Part of the controls, so never in a video.
    private(set) var frameRate = 0
    @ObservationIgnored private var frameCounter = FrameRateCounter()
    /// Whether the fireworks are heard. Videos have sound either way.
    var isSoundOn = UserDefaults.standard.object(forKey: "soundOn") as? Bool ?? true {
        didSet { UserDefaults.standard.set(isSoundOn, forKey: "soundOn") }
    }

    @ObservationIgnored let renderer: Renderer?
    @ObservationIgnored private var recorder: MovieRecorder?
    @ObservationIgnored private let sound = SoundPlayer()
    @ObservationIgnored private var exportTask: Task<Void, Never>?
    @ObservationIgnored private var lastTick: CFTimeInterval?

    init() {
        do {
            renderer = try Renderer()
        } catch {
            renderer = nil
            errorMessage = error.localizedDescription
        }
    }

    /// Moves the show forward by the real time since the last call and records if asked.
    /// - Returns: `false` when the stage should not be redrawn.
    func tick() -> Bool {
        let now = CACurrentMediaTime()
        defer { lastTick = now }
        guard exportProgress == nil, let renderer else { return false }
        if let rate = frameCounter.frame(at: now), rate != frameRate { frameRate = rate }
        session.elapse(lastTick.map { Float(now - $0) } ?? 0)
        let cues = session.takeCues()
        if isSoundOn { sound.play(cues) }
        recorder?.capture(session.simulation, cues: cues, with: renderer)
        return true
    }

    func launch(atX x: Float? = nil) {
        session.perform(.launch(
            style: FireworkStyle.allCases.randomElement() ?? .peony,
            x: x ?? .random(in: -24...24),
            z: .random(in: -26 ... -8)
        ))
    }

    func send(message: String) {
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        session.perform(.message(String(trimmed.prefix(ShowSession.messageLimit))))
    }

    func moveCamera(to pose: CameraPose) {
        let clamped = pose.clamped()
        guard clamped != session.cameraGoal else { return }
        session.perform(.camera(clamped))
    }

    func open(_ url: URL) {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        do {
            session.replay(try Show.decoded(from: Data(contentsOf: url)))
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleRecording() {
        guard let renderer else { return }
        if let recorder {
            self.recorder = nil
            isRecording = false
            Task {
                do {
                    offer(try await recorder.finish(on: renderer.queue))
                } catch {
                    errorMessage = error.localizedDescription
                }
            }
        } else {
            do {
                recorder = try MovieRecorder(
                    device: renderer.device, firstStep: session.simulation.step
                )
                isRecording = true
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    /// Renders the current show from its start into a movie.
    func exportVideo() {
        guard let renderer, exportProgress == nil, !isRecording else { return }
        let show = session.currentShow
        exportProgress = 0
        exportTask = Task {
            do {
                offer(try await show.renderMovie(with: renderer) { exportProgress = $0 })
            } catch is CancellationError {
                // The person stopped it; nothing to report.
            } catch {
                errorMessage = error.localizedDescription
            }
            exportProgress = nil
        }
    }

    func cancelExport() {
        exportTask?.cancel()
    }

    private func offer(_ movie: URL) {
        finishedMovie = movie
        isMovingMovie = true
    }
}
