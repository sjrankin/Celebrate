import SwiftUI

/// Where the message to spell in fireworks is typed.
struct MessageField: View {
    let model: StageModel
    @State private var message = ""
    @FocusState private var isTyping: Bool

    var body: some View {
        HStack {
            TextField("Message to write in the sky", text: $message)
                .textFieldStyle(.roundedBorder)
                .focused($isTyping)
                .onSubmit(ignite)
            Button("Ignite", systemImage: "sparkles", action: ignite)
                .buttonStyle(.borderedProminent)
                .disabled(message.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }

    private func ignite() {
        // Put the keyboard away so it does not cover the words.
        isTyping = false
        model.send(message: message)
    }
}
