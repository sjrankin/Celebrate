import SwiftUI

/// The 3D scene and the gestures that act on it.
struct StageView: View {
    let model: StageModel
    @State private var dragStart: CameraPose?
    @State private var zoomStart: CameraPose?
    @State private var size = CGSize(width: 1, height: 1)

    var body: some View {
        MetalStage(model: model)
            .onGeometryChange(for: CGSize.self) { $0.size } action: { newSize in
                size = newSize
                model.session.setViewAspect(Float(newSize.width / max(newSize.height, 1)))
            }
            // A double tap puts the view back as it started. It must come before the single
            // tap, which otherwise takes both.
            .onTapGesture(count: 2) { model.moveCamera(to: CameraPose()) }
            // A tap launches a rocket under the finger, so the location matters here.
            .onTapGesture { location in
                model.launch(atX: Float(location.x / max(size.width, 1) - 0.5) * 56)
            }
            .gesture(
                DragGesture(minimumDistance: 8)
                    .onChanged { value in
                        let start = dragStart ?? model.session.cameraGoal
                        dragStart = start
                        var pose = start
                        pose.yaw -= Float(value.translation.width) * 0.004
                        pose.pitch += Float(value.translation.height) * 0.002
                        model.moveCamera(to: pose)
                    }
                    .onEnded { _ in dragStart = nil }
            )
            .simultaneousGesture(
                MagnifyGesture()
                    .onChanged { value in
                        let start = zoomStart ?? model.session.cameraGoal
                        zoomStart = start
                        var pose = start
                        pose.distance /= Float(value.magnification)
                        model.moveCamera(to: pose)
                    }
                    .onEnded { _ in zoomStart = nil }
            )
            .accessibilityLabel("Fireworks over the \(model.session.scene.title) scene")
            .accessibilityAction(named: "Launch a firework") { model.launch() }
            .accessibilityAction(named: "Reset the view") { model.moveCamera(to: CameraPose()) }
    }
}
