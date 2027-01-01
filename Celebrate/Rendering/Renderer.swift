import Metal
import simd

/// Draws the current state of a simulation into a texture.
@MainActor
final class Renderer {
    static let outputFormat = MTLPixelFormat.bgra8Unorm
    private static let lightLimit = 24

    let device: MTLDevice
    let queue: MTLCommandQueue

    private let skyPipeline: MTLRenderPipelineState
    private let meshPipeline: MTLRenderPipelineState
    private let spritePipeline: MTLRenderPipelineState
    private let beamPipeline: MTLRenderPipelineState
    private let spectrePipeline: MTLRenderPipelineState
    private let reflectionPipeline: MTLRenderPipelineState
    private let wordReflectionPipeline: MTLRenderPipelineState
    private let brightPipeline: MTLRenderPipelineState
    private let downPipeline: MTLRenderPipelineState
    private let upPipeline: MTLRenderPipelineState
    private let compositePipeline: MTLRenderPipelineState
    private let writeDepth: MTLDepthStencilState
    private let testDepth: MTLDepthStencilState
    private let ignoreDepth: MTLDepthStencilState

    private var meshes: [MeshKind: (buffer: MTLBuffer, count: Int)] = [:]
    private var layout: SceneLayout?
    private var layoutKind: SceneKind?
    private var instanceBuffers: [MeshKind: (buffer: MTLBuffer, count: Int)] = [:]
    /// Targets by output size, so the screen and a recording do not fight over one set.
    private var targets: [SIMD2<Int>: RenderTargets] = [:]

    init() throws {
        guard let device = MTLCreateSystemDefaultDevice(),
              let queue = device.makeCommandQueue(),
              let library = device.makeDefaultLibrary()
        else { throw RenderError.unavailable }
        self.device = device
        self.queue = queue

        func pipeline(
            _ vertex: String, _ fragment: String, format: MTLPixelFormat,
            samples: Int = 1, depth: Bool = false,
            blend: (source: MTLBlendFactor, destination: MTLBlendFactor)? = nil
        ) throws -> MTLRenderPipelineState {
            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = library.makeFunction(name: vertex)
            descriptor.fragmentFunction = library.makeFunction(name: fragment)
            descriptor.rasterSampleCount = samples
            if depth { descriptor.depthAttachmentPixelFormat = RenderTargets.depthFormat }
            let color = descriptor.colorAttachments[0]
            color?.pixelFormat = format
            if let blend {
                color?.isBlendingEnabled = true
                color?.sourceRGBBlendFactor = blend.source
                color?.destinationRGBBlendFactor = blend.destination
                color?.sourceAlphaBlendFactor = blend.source
                color?.destinationAlphaBlendFactor = blend.destination
            }
            return try device.makeRenderPipelineState(descriptor: descriptor)
        }

        let hdr = RenderTargets.colorFormat
        let samples = RenderTargets.sampleCount
        skyPipeline = try pipeline("screenVertex", "skyFragment", format: hdr,
                                   samples: samples, depth: true)
        meshPipeline = try pipeline("meshVertex", "meshFragment", format: hdr,
                                    samples: samples, depth: true)
        spritePipeline = try pipeline("spriteVertex", "spriteFragment", format: hdr,
                                      samples: samples, depth: true,
                                      blend: (.one, .oneMinusSourceAlpha))
        reflectionPipeline = try pipeline("reflectionVertex", "spriteFragment", format: hdr,
                                          blend: (.one, .oneMinusSourceAlpha))
        wordReflectionPipeline = try pipeline(
            "wordReflectionVertex", "spriteFragment", format: hdr,
            blend: (.one, .oneMinusSourceAlpha)
        )
        beamPipeline = try pipeline("meshVertex", "beamFragment", format: hdr,
                                    samples: samples, depth: true, blend: (.one, .one))
        spectrePipeline = try pipeline("meshVertex", "spectreFragment", format: hdr,
                                       samples: samples, depth: true,
                                       blend: (.one, .oneMinusSourceAlpha))
        brightPipeline = try pipeline("screenVertex", "brightFragment", format: hdr)
        downPipeline = try pipeline("screenVertex", "blurFragment", format: hdr)
        upPipeline = try pipeline("screenVertex", "blurFragment", format: hdr, blend: (.one, .one))
        compositePipeline = try pipeline("screenVertex", "compositeFragment",
                                         format: Self.outputFormat)

        func depthState(_ compare: MTLCompareFunction, write: Bool) throws -> MTLDepthStencilState {
            let descriptor = MTLDepthStencilDescriptor()
            descriptor.depthCompareFunction = compare
            descriptor.isDepthWriteEnabled = write
            guard let state = device.makeDepthStencilState(descriptor: descriptor) else {
                throw RenderError.unavailable
            }
            return state
        }
        writeDepth = try depthState(.less, write: true)
        testDepth = try depthState(.less, write: false)
        ignoreDepth = try depthState(.always, write: false)

        for kind in MeshKind.allCases {
            let vertices = [Vertex].mesh(kind)
            guard let buffer = makeBuffer(vertices) else { throw RenderError.unavailable }
            meshes[kind] = (buffer, vertices.count)
        }
    }

    private func makeBuffer<T>(_ values: [T]) -> MTLBuffer? {
        values.withUnsafeBytes { bytes in
            guard let base = bytes.baseAddress else { return nil }
            return device.makeBuffer(bytes: base, length: bytes.count)
        }
    }

    private func prepareLayout(_ kind: SceneKind) -> SceneLayout {
        if kind == layoutKind, let layout { return layout }
        let newLayout = SceneLayout.layout(for: kind)
        instanceBuffers = newLayout.instances.compactMapValues { instances in
            makeBuffer(instances).map { ($0, instances.count) }
        }
        layout = newLayout
        layoutKind = kind
        return newLayout
    }

    private func targets(width: Int, height: Int) -> RenderTargets? {
        let key = SIMD2(width, height)
        if let existing = targets[key] { return existing }
        // Window resizing would otherwise pile up textures.
        if targets.count > 1 { targets.removeAll() }
        let made = RenderTargets(device: device, width: width, height: height)
        targets[key] = made
        return made
    }

    private func uniforms(
        _ simulation: Simulation, _ layout: SceneLayout, aspect: Float, lightCount: Int
    ) -> Uniforms {
        let pose = simulation.camera
        // A slow sway keeps the view alive when nobody is steering.
        let yaw = pose.yaw + sin(simulation.time * 0.09) * 0.07
        let target = CameraPose.target
        let eye = pose.position(yaw: yaw)

        // A video of a tall window shows as much sky as the window did.
        let tangent = max(CameraPose.tangent(aspect: aspect),
                          CameraPose.tangent(aspect: simulation.viewAspect))
        let view = float4x4.lookAt(eye: eye, target: target)
        let projection = float4x4.perspective(
            tangent: tangent, aspect: aspect, near: 1, far: 600
        )
        let viewProjection = projection * view
        let atmosphere = layout.atmosphere
        /// Screen height of a point, from -1 at the bottom to 1 at the top.
        func screenHeight(_ point: SIMD3<Float>) -> Float {
            let clip = viewProjection * SIMD4(point, 1)
            return clip.y / clip.w
        }
        return Uniforms(
            viewProjection: viewProjection,
            inverseViewProjection: viewProjection.inverse,
            cameraPosition: SIMD4(eye, 1),
            cameraRight: [view.columns.0.x, view.columns.1.x, view.columns.2.x, 0],
            cameraUp: [view.columns.0.y, view.columns.1.y, view.columns.2.y, 0],
            skyTop: SIMD4(atmosphere.skyTop * 0.4, atmosphere.showsMoonAndStars ? 1 : 0),
            skyHorizon: SIMD4(atmosphere.skyHorizon * 0.3, 1),
            moonDirection: SIMD4(normalize(atmosphere.moonDirection), 0),
            moonColor: SIMD4(atmosphere.moonColor, 1),
            ambient: SIMD4(atmosphere.ambient, 1),
            options: [simulation.time, Float(lightCount), 0, 0],
            mirror: [screenHeight([0, 0, -20]), screenHeight([0, 13, 0]), 0.55, 0]
        )
    }

    /// Adds the drawing commands for one frame to `commands`.
    func draw(_ simulation: Simulation, into output: MTLTexture, using commands: MTLCommandBuffer) {
        guard let targets = targets(width: output.width, height: output.height) else { return }
        let layout = prepareLayout(simulation.scene)

        var moving = layout.moving(
            seed: simulation.seed, time: simulation.time, timing: simulation.timing,
            aspect: simulation.viewAspect
        )
        moving.add(simulation.pinwheels)
        var lights = simulation.flashes.suffix(8).map {
            PointLight(at: $0.position, color: $0.color * ($0.intensity * 1.6), reach: 26)
        }
        lights += moving.lights
        lights += layout.lights.prefix(Self.lightLimit - lights.count)
        var uniforms = uniforms(
            simulation, layout,
            aspect: Float(output.width) / Float(output.height), lightCount: lights.count
        )
        if let spot = moving.spot {
            uniforms.spotPosition = SIMD4(spot.position, 1)
            uniforms.spotDirection = SIMD4(spot.direction, 0)
            uniforms.spotColor = SIMD4(spot.color, 1)
        }
        uniforms.options.z = Float(output.width)
        uniforms.options.w = Float(output.height)
        let uniformSize = MemoryLayout<Uniforms>.stride
        // The message's embers must stay last.
        let sprites = moving.sprites + [Sprite].sprites(for: simulation)
        let spriteBuffer = makeBuffer(sprites)
        // The message's embers are last in the list, and are mirrored their own way.
        let words = simulation.embers.count
        let others = sprites.count - words
        let mirrored = layout.hasWater ? spriteBuffer : nil
        drawReflection(
            mirrored, range: 0..<others, with: reflectionPipeline, uniforms: &uniforms,
            into: targets.reflection, using: commands
        )
        drawReflection(
            mirrored, range: others..<sprites.count, with: wordReflectionPipeline,
            uniforms: &uniforms, into: targets.wordReflection, using: commands
        )
        if lights.isEmpty { lights = [PointLight(at: .zero, color: .zero, reach: 1)] }

        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = targets.multisample
        pass.colorAttachments[0].resolveTexture = targets.resolved
        pass.colorAttachments[0].loadAction = .dontCare
        pass.colorAttachments[0].storeAction = .multisampleResolve
        pass.depthAttachment.texture = targets.depth
        pass.depthAttachment.loadAction = .clear
        pass.depthAttachment.clearDepth = 1
        pass.depthAttachment.storeAction = .dontCare
        guard let encoder = commands.makeRenderCommandEncoder(descriptor: pass) else { return }

        encoder.setRenderPipelineState(skyPipeline)
        encoder.setDepthStencilState(ignoreDepth)
        encoder.setFragmentBytes(&uniforms, length: uniformSize, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)

        encoder.setRenderPipelineState(meshPipeline)
        encoder.setDepthStencilState(writeDepth)
        encoder.setVertexBytes(&uniforms, length: uniformSize, index: 2)
        lights.withUnsafeBytes { bytes in
            encoder.setFragmentBytes(bytes.baseAddress!, length: bytes.count, index: 1)
        }
        encoder.setFragmentTexture(targets.reflection, index: 0)
        encoder.setFragmentTexture(targets.wordReflection, index: 1)
        for (kind, instances) in instanceBuffers {
            guard let mesh = meshes[kind] else { continue }
            encoder.setVertexBuffer(mesh.buffer, offset: 0, index: 0)
            encoder.setVertexBuffer(instances.buffer, offset: 0, index: 1)
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: mesh.count,
                                   instanceCount: instances.count)
        }

        for (kind, instances) in moving.instances {
            guard let mesh = meshes[kind], let buffer = makeBuffer(instances) else { continue }
            encoder.setVertexBuffer(mesh.buffer, offset: 0, index: 0)
            encoder.setVertexBuffer(buffer, offset: 0, index: 1)
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: mesh.count,
                                   instanceCount: instances.count)
        }

        if !moving.beams.isEmpty, let mesh = meshes[.cone], let buffer = makeBuffer(moving.beams) {
            encoder.setRenderPipelineState(beamPipeline)
            encoder.setDepthStencilState(testDepth)
            encoder.setVertexBuffer(mesh.buffer, offset: 0, index: 0)
            encoder.setVertexBuffer(buffer, offset: 0, index: 1)
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: mesh.count,
                                   instanceCount: moving.beams.count)
        }

        if !moving.glows.isEmpty {
            encoder.setRenderPipelineState(beamPipeline)
            encoder.setDepthStencilState(testDepth)
            encoder.setFragmentBytes(&uniforms, length: uniformSize, index: 0)
            for (kind, instances) in moving.glows {
                guard let mesh = meshes[kind], let buffer = makeBuffer(instances) else { continue }
                encoder.setVertexBuffer(mesh.buffer, offset: 0, index: 0)
                encoder.setVertexBuffer(buffer, offset: 0, index: 1)
                encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: mesh.count,
                                       instanceCount: instances.count)
            }
        }

        if !moving.spectres.isEmpty {
            encoder.setRenderPipelineState(spectrePipeline)
            encoder.setDepthStencilState(testDepth)
            encoder.setFragmentBytes(&uniforms, length: uniformSize, index: 0)
            for (kind, instances) in moving.spectres {
                guard let mesh = meshes[kind], let buffer = makeBuffer(instances) else { continue }
                encoder.setVertexBuffer(mesh.buffer, offset: 0, index: 0)
                encoder.setVertexBuffer(buffer, offset: 0, index: 1)
                encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: mesh.count,
                                       instanceCount: instances.count)
            }
        }

        if let buffer = spriteBuffer {
            encoder.setRenderPipelineState(spritePipeline)
            encoder.setDepthStencilState(testDepth)
            encoder.setVertexBuffer(buffer, offset: 0, index: 0)
            encoder.setVertexBytes(&uniforms, length: uniformSize, index: 1)
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6,
                                   instanceCount: sprites.count)
        }
        encoder.endEncoding()

        // Bloom: shrink the bright parts step by step, then add them back together.
        filter(commands, brightPipeline, from: [targets.resolved], to: targets.bloom[0])
        for level in 1..<targets.bloom.count {
            filter(commands, downPipeline,
                   from: [targets.bloom[level - 1]], to: targets.bloom[level])
        }
        for level in (0..<targets.bloom.count - 1).reversed() {
            filter(commands, upPipeline, from: [targets.bloom[level + 1]], to: targets.bloom[level],
                   load: .load)
        }
        filter(commands, compositePipeline, from: [targets.resolved, targets.bloom[0]], to: output)
    }

    /// Draws the lights upside down below the water line. Without water it only clears.
    private func drawReflection(
        _ sprites: MTLBuffer?, range: Range<Int>, with pipeline: MTLRenderPipelineState,
        uniforms: inout Uniforms, into texture: MTLTexture, using commands: MTLCommandBuffer
    ) {
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = texture
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].storeAction = .store
        guard let encoder = commands.makeRenderCommandEncoder(descriptor: pass) else { return }
        if let sprites, !range.isEmpty {
            encoder.setRenderPipelineState(pipeline)
            encoder.setVertexBuffer(
                sprites, offset: range.lowerBound * MemoryLayout<Sprite>.stride, index: 0
            )
            encoder.setVertexBytes(&uniforms, length: MemoryLayout<Uniforms>.stride, index: 1)
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6,
                                   instanceCount: range.count)
        }
        encoder.endEncoding()
    }

    private func filter(
        _ commands: MTLCommandBuffer, _ pipeline: MTLRenderPipelineState,
        from sources: [MTLTexture], to destination: MTLTexture, load: MTLLoadAction = .dontCare
    ) {
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = destination
        pass.colorAttachments[0].loadAction = load
        pass.colorAttachments[0].storeAction = .store
        guard let encoder = commands.makeRenderCommandEncoder(descriptor: pass) else { return }
        encoder.setRenderPipelineState(pipeline)
        for (index, source) in sources.enumerated() {
            encoder.setFragmentTexture(source, index: index)
        }
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()
    }
}
