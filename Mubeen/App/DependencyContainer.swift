import Foundation

@MainActor
final class DependencyContainer {
    let boardRepository: BoardRepository

    init() {
        self.boardRepository = BoardRepository()
    }
}
