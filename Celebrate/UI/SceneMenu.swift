import SwiftUI

struct SceneMenu: View {
    let session: ShowSession

    var body: some View {
        Menu(session.scene.title, systemImage: session.scene.symbol) {
            ForEach(SceneGroup.allCases) { group in
                Menu(group.title, systemImage: group.symbol) {
                    ForEach(group.scenes) { kind in
                        Button(kind.title, systemImage: kind.symbol) {
                            session.perform(.changeScene(kind))
                        }
                    }
                }
            }
        }
        .fixedSize()
    }
}
