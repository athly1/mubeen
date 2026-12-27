import SwiftUI

@main struct MubeenApp: App {
    // Created once at launch and shared with every screen through the environment.
    @State private var boardRepository = BoardRepository()
    @State private var audioPlayer = AudioPlayer()

    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.light)
                .environment(boardRepository)
                .environment(audioPlayer)
        }
    }
}
