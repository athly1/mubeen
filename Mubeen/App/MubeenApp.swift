import SwiftUI

@main struct MubeenApp: App {
    // Created once at launch and shared with every screen through the environment.
    @State private var boardRepository = BoardRepository()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(boardRepository)
        }
    }
}
