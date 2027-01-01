import MetalKit

/// Draws a frame whenever the Metal view asks for one.
@MainActor
final class StageCoordinator: NSObject, MTKViewDelegate {
    let model: StageModel

    init(model: StageModel) {
        self.model = model
    }

    func makeView() -> MTKView {
        let view = MTKView(frame: .zero, device: model.renderer?.device)
        view.colorPixelFormat = Renderer.outputFormat
        view.preferredFramesPerSecond = Show.stepsPerSecond
        view.delegate = self
        return view
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard model.tick(),
              let renderer = model.renderer,
              let drawable = view.currentDrawable,
              let commands = renderer.queue.makeCommandBuffer()
        else { return }
        renderer.draw(model.session.simulation, into: drawable.texture, using: commands)
        commands.present(drawable)
        commands.commit()
    }
}
