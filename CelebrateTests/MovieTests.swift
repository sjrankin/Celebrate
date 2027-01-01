import AVFoundation
import CoreImage
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import Celebrate

@MainActor
struct MovieTests {
    @Test func showRendersToAPlayableMovie() async throws {
        var show = Show(seed: 5, scene: .winter)
        show.duration = 90
        let renderer = try Renderer()
        let url = try await show.renderMovie(with: renderer) { _ in }
        defer { try? FileManager.default.removeItem(at: url) }

        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration)
        let track = try #require(try await asset.loadTracks(withMediaType: .video).first)
        let size = try await track.load(.naturalSize)
        #expect(abs(duration.seconds - 1.5) < 0.1)
        #expect(size == CGSize(width: VideoSize.landscape.width, height: VideoSize.landscape.height))
        #expect(try await asset.loadTracks(withMediaType: .audio).count == 1)
    }

    @Test func recordingCarriesOnWhenTheShowStartsOver() async throws {
        let session = ShowSession(seed: 2)
        for _ in 0..<40 { session.advance() }
        session.startRecording()
        for _ in 0..<30 { session.advance() }
        session.startOver(seed: 3)
        for _ in 0..<30 { session.advance() }
        let takes = session.stopRecording()
        #expect(takes.map(\.start) == [40, 0])
        #expect(takes.map(\.length) == [30, 30])

        let url = try await takes.renderMovie(with: Renderer(), size: .portrait) { _ in }
        defer { try? FileManager.default.removeItem(at: url) }
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration)
        #expect(abs(duration.seconds - 1) < 0.1)
        let track = try #require(try await asset.loadTracks(withMediaType: .video).first)
        let size = try await track.load(.naturalSize)
        #expect(size == CGSize(width: 1080, height: 1920))
    }

    @Test func videoFollowsHowTheScreenIsHeld() {
        let session = ShowSession(seed: 2)
        session.setViewAspect(0.46)
        #expect(VideoSize(viewAspect: session.screenAspect) == .portrait)
        session.setViewAspect(2.1)
        #expect(VideoSize(viewAspect: session.screenAspect) == .landscape)
    }

    /// Stills of the rocket lifting off and the saucer at work, minutes into a show.
    @Test func launchPadMomentsRenderStills() async throws {
        let renderer = try Renderer()
        let launch = try #require(Occurrence.latest(
            seed: 11, salt: 0x0A57_0001, interval: EventTiming.normal.rocketInterval,
            time: 200
        ))
        let visit = try #require(Occurrence.latest(
            seed: 11, salt: 0x0F0_0002, interval: EventTiming.normal.saucerInterval,
            time: 300
        ))
        let folder = URL.temporaryDirectory.appending(path: "CelebrateStills")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var simulation = Simulation(seed: 11, scene: .launchPad, automatic: false)
        let pool = try FramePool(device: renderer.device)
        let moments = [("liftoff", launch.start + 6), ("abduction", visit.start + 25.5)]
        for (name, time) in moments.sorted(by: { $0.1 < $1.1 }) {
            while simulation.time < time { simulation.advance() }
            let target = try #require(pool.next())
            let commands = try #require(renderer.queue.makeCommandBuffer())
            renderer.draw(simulation, into: target.texture, using: commands)
            await commands.submit()
            let picture = CIImage(cvPixelBuffer: target.buffer)
            let image = try #require(
                CIContext().createCGImage(picture, from: picture.extent)
            )
            let file = folder.appending(path: "pad-\(name).png")
            let destination = try #require(CGImageDestinationCreateWithURL(
                file as CFURL, UTType.png.identifier as CFString, 1, nil
            ))
            CGImageDestinationAddImage(destination, image, nil)
            #expect(CGImageDestinationFinalize(destination))
        }
    }

    @Test func fountainsRenderAStill() async throws {
        let renderer = try Renderer()
        var simulation = Simulation(seed: 4, scene: .plain, automatic: true)
        while simulation.time < 33 { simulation.advance() }
        let pool = try FramePool(device: renderer.device)
        let target = try #require(pool.next())
        let commands = try #require(renderer.queue.makeCommandBuffer())
        renderer.draw(simulation, into: target.texture, using: commands)
        await commands.submit()
        let picture = CIImage(cvPixelBuffer: target.buffer)
        let image = try #require(CIContext().createCGImage(picture, from: picture.extent))
        let folder = URL.temporaryDirectory.appending(path: "CelebrateStills")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appending(path: "fountains.png")
        let destination = try #require(CGImageDestinationCreateWithURL(
            file as CFURL, UTType.png.identifier as CFString, 1, nil
        ))
        CGImageDestinationAddImage(destination, image, nil)
        #expect(CGImageDestinationFinalize(destination))
    }

    @Test func serpentBurstRendersAStill() async throws {
        let renderer = try Renderer()
        var simulation = Simulation(seed: 4, scene: .plain, automatic: false)
        simulation.apply(.launch(style: .serpent, x: 0, z: -10))
        while simulation.flashes.isEmpty { simulation.advance() }
        for _ in 0..<55 { simulation.advance() }
        let pool = try FramePool(device: renderer.device)
        let target = try #require(pool.next())
        let commands = try #require(renderer.queue.makeCommandBuffer())
        renderer.draw(simulation, into: target.texture, using: commands)
        await commands.submit()
        let picture = CIImage(cvPixelBuffer: target.buffer)
        let image = try #require(CIContext().createCGImage(picture, from: picture.extent))
        let folder = URL.temporaryDirectory.appending(path: "CelebrateStills")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appending(path: "serpent.png")
        let destination = try #require(CGImageDestinationCreateWithURL(
            file as CFURL, UTType.png.identifier as CFString, 1, nil
        ))
        CGImageDestinationAddImage(destination, image, nil)
        #expect(CGImageDestinationFinalize(destination))
    }

    /// Writes one still per scene so the artwork can be looked over.
    @Test func everySceneRendersAStill() async throws {
        let renderer = try Renderer()
        let folder = URL.temporaryDirectory.appending(path: "CelebrateStills")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for scene in SceneKind.allCases {
            var show = Show(seed: 11, scene: scene)
            show.record(.message("Happy Holidays"), at: 60)
            // One scene covers the whole life of a message; the rest only need the words.
            let moments = scene == .town
                ? [("burst", 170), ("gathering", 270), ("formed", 420), ("falling", 640)]
                : [("formed", 420)]
            show.duration = (moments.last?.1 ?? 0) + 10
            let url = try await show.renderMovie(with: renderer) { _ in }
            defer { try? FileManager.default.removeItem(at: url) }

            let generator = AVAssetImageGenerator(asset: AVURLAsset(url: url))
            generator.requestedTimeToleranceBefore = .zero
            generator.requestedTimeToleranceAfter = .zero
            for (name, step) in moments {
                let image = try await generator.image(at: CMTime(value: CMTimeValue(step),
                                                                 timescale: 60)).image
                let file = folder.appending(path: "\(scene.rawValue)-\(name).png")
                let destination = try #require(CGImageDestinationCreateWithURL(
                    file as CFURL, UTType.png.identifier as CFString, 1, nil
                ))
                CGImageDestinationAddImage(destination, image, nil)
                #expect(CGImageDestinationFinalize(destination))
            }
        }
        print("Stills in \(folder.path(percentEncoded: false))")
    }
}
