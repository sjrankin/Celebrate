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
    /// Set once a movie has gone into the photo library.
    var isShowingSavedNotice = false
    /// Why a movie could not go into the photo library. It can still be saved as a file.
    var photoLibraryProblem: String?
    /// Puts a movie in the photo library, where there is one to use. The Mac asks where
    /// to save instead.
    @ObservationIgnored var saveToPhotos: (@Sendable (URL) async throws -> Void)?
    var errorMessage: String?
    /// Frames drawn on screen per second. Part of the controls, so never in a video.
    private(set) var frameRate = 0
    @ObservationIgnored private var frameCounter = FrameRateCounter()
    /// Whether the fireworks are heard. Videos have sound either way.
    var isSoundOn = UserDefaults.standard.object(forKey: "soundOn") as? Bool ?? true {
        didSet { UserDefaults.standard.set(isSoundOn, forKey: "soundOn") }
    }

    @ObservationIgnored let renderer: Renderer?
    /// The shape of the video being recorded, fixed when recording starts.
    @ObservationIgnored private var recordingSize = VideoSize.landscape
    @ObservationIgnored private let sound = SoundPlayer()
    @ObservationIgnored private var exportTask: Task<Void, Never>?
    @ObservationIgnored private var lastTick: CFTimeInterval?

    init() {
        #if os(iOS)
        saveToPhotos = { try await $0.saveToPhotoLibrary() }
        #endif
        do {
            renderer = try Renderer()
        } catch {
            renderer = nil
            errorMessage = error.localizedDescription
        }
    }

    /// Moves the show forward by the real time since the last call.
    /// - Returns: `false` when the stage should not be redrawn.
    func tick() -> Bool {
        let now = CACurrentMediaTime()
        defer { lastTick = now }
        guard exportProgress == nil, renderer != nil else { return false }
        if let rate = frameCounter.frame(at: now), rate != frameRate { frameRate = rate }
        session.elapse(lastTick.map { Float(now - $0) } ?? 0)
        let cues = session.takeCues()
        if isSoundOn { sound.play(cues) }
        return true
    }

    func launch(atX x: Float? = nil) {
        session.perform(.launch(
            style: FireworkStyle.common.randomElement() ?? .peony,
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
        if isRecording {
            isRecording = false
            makeVideo(of: session.stopRecording(), size: recordingSize)
        } else if exportProgress == nil {
            recordingSize = VideoSize(viewAspect: session.screenAspect)
            session.startRecording()
            isRecording = true
        }
    }

    /// Renders the current show from its start into a movie.
    func exportVideo() {
        guard !isRecording else { return }
        makeVideo(
            of: [Take(show: session.currentShow)],
            size: VideoSize(viewAspect: session.screenAspect)
        )
    }

    private func makeVideo(of takes: [Take], size: VideoSize) {
        guard let renderer, exportProgress == nil else { return }
        exportProgress = 0
        exportTask = Task {
            do {
                let movie = try await takes.renderMovie(with: renderer, size: size) {
                    exportProgress = $0
                }
                await offer(movie)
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

    /// Keeps a finished movie: in the photo library if possible, otherwise wherever the
    /// person chooses.
    func offer(_ movie: URL) async {
        finishedMovie = movie
        guard let saveToPhotos else {
            isMovingMovie = true
            return
        }
        do {
            try await saveToPhotos(movie)
            finishedMovie = nil
            isShowingSavedNotice = true
        } catch {
            photoLibraryProblem = error.localizedDescription
        }
    }
}
