import SwiftUI

@main
struct MubeenApp: App {
    private let dependencies = DependencyContainer()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(dependencies.boardRepository)
                .environment(dependencies.audioPlayer)
                .environment(dependencies.modelingCoordinator)
                .environment(dependencies.modelingScenarioRepository)
        }
    }
}
