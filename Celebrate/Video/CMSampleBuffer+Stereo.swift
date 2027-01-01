import CoreMedia

extension CMSampleBuffer {
    /// Wraps interleaved stereo floating point samples.
    static func stereo(
        _ samples: [Float], start: Int, sampleRate: Double
    ) throws -> CMSampleBuffer {
        let bytesPerFrame = UInt32(MemoryLayout<Float>.size * 2)
        let format = try CMAudioFormatDescription(audioStreamBasicDescription:
            AudioStreamBasicDescription(
                mSampleRate: sampleRate, mFormatID: kAudioFormatLinearPCM,
                mFormatFlags: kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked,
                mBytesPerPacket: bytesPerFrame, mFramesPerPacket: 1,
                mBytesPerFrame: bytesPerFrame, mChannelsPerFrame: 2,
                mBitsPerChannel: 32, mReserved: 0
            )
        )
        let block = try CMBlockBuffer(length: samples.count * MemoryLayout<Float>.size)
        try samples.withUnsafeBytes { try block.replaceDataBytes(with: $0) }
        return try CMSampleBuffer(
            dataBuffer: block, formatDescription: format, numSamples: samples.count / 2,
            presentationTimeStamp: CMTime(value: CMTimeValue(start),
                                          timescale: CMTimeScale(sampleRate)),
            packetDescriptions: []
        )
    }
}
