import Foundation
import SwiftData

@MainActor
final class DependencyContainer {
    let boardRepository: BoardRepository
    let audioPlayer: AudioPlayer
    let modelingCoordinator: ModelingCoordinator
    let modelingScenarioRepository: ModelingScenarioRepository

    init(context: ModelContext) {
        self.boardRepository = BoardRepository(context: context)
        self.audioPlayer = AudioPlayer()
        self.modelingCoordinator = ModelingCoordinator()
        self.modelingScenarioRepository = ModelingScenarioRepository()
    }
}
