import AVFoundation

/// Writes frames and sound into an H.264 movie file.
actor VideoWriter {
    static let width = 1920
    static let height = 1080

    let url: URL
    private let writer: AVAssetWriter
    private let input: AVAssetWriterInput
    private let adaptor: AVAssetWriterInputPixelBufferAdaptor
    private let audio: AVAssetWriterInput
    private var frameCount = 0
    /// Waiting for their track to accept them. The writer interleaves the two tracks, so
    /// waiting on one of them alone can stall for good while it waits for the other.
    private var pictures: [VideoFrame] = []
    private var sounds: [CMSampleBuffer] = []

    init(url: URL) throws {
        self.url = url
        try? FileManager.default.removeItem(at: url)
        writer = try AVAssetWriter(outputURL: url, fileType: .mov)
        input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: Self.width,
            AVVideoHeightKey: Self.height,
            AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 16_000_000],
        ])
        input.expectsMediaDataInRealTime = false
        adaptor = AVAssetWriterInputPixelBufferAdaptor(
            assetWriterInput: input, sourcePixelBufferAttributes: nil
        )
        audio = AVAssetWriterInput(mediaType: .audio, outputSettings: [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVSampleRateKey: SoundBank.sampleRate,
            AVNumberOfChannelsKey: 2,
            AVEncoderBitRateKey: 128_000,
        ])
        audio.expectsMediaDataInRealTime = false
        guard writer.canAdd(input), writer.canAdd(audio) else { throw VideoError.cannotStart }
        writer.add(input)
        writer.add(audio)
        guard writer.startWriting() else { throw writer.error ?? VideoError.cannotStart }
        writer.startSession(atSourceTime: .zero)
    }

    func append(_ sample: MovieSample) async throws {
        switch sample {
        case .picture(let frame):
            pictures.append(frame)
        case .sound(let samples, let start):
            sounds.append(try CMSampleBuffer.stereo(
                samples, start: start, sampleRate: SoundBank.sampleRate
            ))
        }
        try drain()
        // Hold the caller back only while both tracks have plenty to work with.
        while pictures.count > 8 || sounds.count > 120 {
            if pictures.isEmpty || sounds.isEmpty { break }
            try await Task.sleep(for: .milliseconds(2))
            try drain()
        }
    }

    /// Gives each track as much as it will take.
    private func drain() throws {
        guard writer.status == .writing else { throw writer.error ?? VideoError.cannotStart }
        var moved = true
        while moved {
            moved = false
            if let frame = pictures.first, input.isReadyForMoreMediaData {
                let time = CMTime(value: CMTimeValue(frame.step),
                                  timescale: CMTimeScale(Show.stepsPerSecond))
                guard adaptor.append(frame.buffer, withPresentationTime: time) else {
                    throw writer.error ?? VideoError.cannotStart
                }
                pictures.removeFirst()
                frameCount += 1
                moved = true
            }
            if let buffer = sounds.first, audio.isReadyForMoreMediaData {
                guard audio.append(buffer) else { throw writer.error ?? VideoError.cannotStart }
                sounds.removeFirst()
                moved = true
            }
        }
    }

    /// Closes the file and returns where it is.
    func finish() async throws -> URL {
        guard frameCount + pictures.count > 0 else {
            writer.cancelWriting()
            throw VideoError.empty
        }
        var soundClosed = false
        var pictureClosed = false
        while !soundClosed || !pictureClosed {
            try drain()
            // Closing a finished track lets the writer accept the rest of the other one.
            if sounds.isEmpty && !soundClosed {
                audio.markAsFinished()
                soundClosed = true
            }
            if pictures.isEmpty && !pictureClosed {
                input.markAsFinished()
                pictureClosed = true
            }
            try await Task.sleep(for: .milliseconds(2))
        }
        await writer.finishWriting()
        if let error = writer.error { throw error }
        return url
    }

    func cancel() {
        writer.cancelWriting()
        try? FileManager.default.removeItem(at: url)
    }
}
