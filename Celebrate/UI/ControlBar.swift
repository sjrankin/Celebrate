import SwiftUI

struct ControlBar: View {
    let model: StageModel
    let save: () -> Void
    let open: () -> Void

    var body: some View {
        VStack {
            if model.session.isReplaying {
                HStack {
                    Label("Replaying", systemImage: "play.fill")
                    Text(Duration.seconds(model.session.seconds),
                         format: .time(pattern: .minuteSecond))
                        .monospacedDigit()
                    Spacer()
                    Button("Take Over", systemImage: "hand.raised") { model.session.takeOver() }
                }
            }

            HStack {
                SceneMenu(session: model.session)
                    .disabled(model.session.isReplaying)
                Button("Launch", systemImage: "flame") { model.launch() }
                    .keyboardShortcut("l")
                    .disabled(model.session.isReplaying)
                Toggle("Auto", systemImage: "repeat", isOn: Binding(
                    get: { model.session.isAutomatic },
                    set: { model.session.perform(.automatic($0)) }
                ))
                .toggleStyle(.button)
                .disabled(model.session.isReplaying)
                Button(
                    model.isSoundOn ? "Sound On" : "Sound Off",
                    systemImage: model.isSoundOn ? "speaker.wave.2" : "speaker.slash"
                ) {
                    model.isSoundOn.toggle()
                }
                Toggle("Debug", systemImage: "ladybug", isOn: Binding(
                    get: { model.session.hasQuickEvents },
                    set: { model.session.perform(.quickEvents($0)) }
                ))
                .toggleStyle(.button)
                .help("Make rockets, saucers, balloons, eggs, the police car, and shy giants come sooner")
                .disabled(model.session.isReplaying)
                Spacer()
                Text("\(model.frameRate) fps")
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .accessibilityLabel("\(model.frameRate) frames per second")
                Button(
                    model.isRecording ? "Stop" : "Record",
                    systemImage: model.isRecording ? "stop.circle.fill" : "record.circle"
                ) {
                    model.toggleRecording()
                }
                .tint(model.isRecording ? .red : nil)
                .keyboardShortcut("r")
                ShowMenu(model: model, save: save, open: open)
            }
            .labelStyle(.adaptive)

            MessageField(model: model)
                .disabled(model.session.isReplaying)
        }
        .padding()
        .background(.regularMaterial)
    }
}
