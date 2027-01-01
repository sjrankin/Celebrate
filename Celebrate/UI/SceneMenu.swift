import SwiftUI

struct SceneMenu: View {
    let session: ShowSession

    var body: some View {
        Menu(session.scene.title, systemImage: session.scene.symbol) {
            ForEach(SceneKind.allCases) { kind in
                Button(kind.title, systemImage: kind.symbol) {
                    session.perform(.changeScene(kind))
                }
            }
        }
        .fixedSize()
    }
}
