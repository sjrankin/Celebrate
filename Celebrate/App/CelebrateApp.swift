import SwiftUI

@main
struct CelebrateApp: App {
    var body: some Scene {
        #if os(macOS)
        // A single `Window` quits the app when it is closed.
        Window("Celebrate", id: "stage") {
            ContentView()
                .frame(minWidth: 720, minHeight: 480)
        }
        .defaultSize(width: 1280, height: 800)
        #else
        WindowGroup {
            ContentView()
        }
        #endif
    }
}
