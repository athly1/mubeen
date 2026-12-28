import Foundation

@MainActor
final class DependencyContainer {
    let boardRepository: BoardRepository
    let audioPlayer: AudioPlayer
    let modelingCoordinator: ModelingCoordinator
    let modelingScenarioRepository: ModelingScenarioRepository

    init() {
        self.boardRepository = BoardRepository()
        self.audioPlayer = AudioPlayer()
        self.modelingCoordinator = ModelingCoordinator()
        self.modelingScenarioRepository = ModelingScenarioRepository()
    }
}
