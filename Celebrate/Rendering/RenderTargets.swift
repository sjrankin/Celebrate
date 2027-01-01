import Metal

/// The off-screen textures needed to draw one output size.
struct RenderTargets {
    static let sampleCount = 4
    static let colorFormat = MTLPixelFormat.rgba16Float
    static let depthFormat = MTLPixelFormat.depth32Float
    static let bloomLevels = 4

    let width: Int
    let height: Int
    let multisample: MTLTexture
    let depth: MTLTexture
    let resolved: MTLTexture
    /// Mirror image of the lights, sampled by water.
    let reflection: MTLTexture
    /// Mirror image of the message, kept apart so that the water can disturb it less.
    let wordReflection: MTLTexture
    let bloom: [MTLTexture]

    init?(device: MTLDevice, width: Int, height: Int) {
        func texture(
            _ format: MTLPixelFormat, _ w: Int, _ h: Int, samples: Int = 1
        ) -> MTLTexture? {
            let descriptor = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: format, width: max(1, w), height: max(1, h), mipmapped: false
            )
            descriptor.usage = [.renderTarget, .shaderRead]
            descriptor.storageMode = .private
            if samples > 1 {
                descriptor.textureType = .type2DMultisample
                descriptor.sampleCount = samples
                descriptor.usage = .renderTarget
            }
            return device.makeTexture(descriptor: descriptor)
        }

        guard
            let multisample = texture(Self.colorFormat, width, height, samples: Self.sampleCount),
            let depth = texture(Self.depthFormat, width, height, samples: Self.sampleCount),
            let resolved = texture(Self.colorFormat, width, height),
            let reflection = texture(Self.colorFormat, width / 2, height / 2),
            let wordReflection = texture(Self.colorFormat, width / 2, height / 2)
        else { return nil }
        let bloom = (1...Self.bloomLevels).compactMap {
            texture(Self.colorFormat, width >> $0, height >> $0)
        }
        guard bloom.count == Self.bloomLevels else { return nil }

        self.width = width
        self.height = height
        self.multisample = multisample
        self.depth = depth
        self.resolved = resolved
        self.reflection = reflection
        self.wordReflection = wordReflection
        self.bloom = bloom
    }
}
