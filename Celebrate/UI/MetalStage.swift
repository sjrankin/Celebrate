import MetalKit
import SwiftUI

#if os(macOS)
private typealias PlatformViewRepresentable = NSViewRepresentable
#else
private typealias PlatformViewRepresentable = UIViewRepresentable
#endif

/// Hosts the Metal view. SwiftUI has no native equivalent, so this bridges to MetalKit.
struct MetalStage: PlatformViewRepresentable {
    let model: StageModel

    func makeCoordinator() -> StageCoordinator {
        StageCoordinator(model: model)
    }

    #if os(macOS)
    func makeNSView(context: Context) -> MTKView { context.coordinator.makeView() }
    func updateNSView(_ view: MTKView, context: Context) {}
    #else
    func makeUIView(context: Context) -> MTKView { context.coordinator.makeView() }
    func updateUIView(_ view: MTKView, context: Context) {}
    #endif
}
