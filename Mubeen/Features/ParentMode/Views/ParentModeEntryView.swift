import SwiftUI

/// Stable integration point for app navigation.
///
/// The Main Board can present this view whenever its parent-mode action is
/// invoked; Parent Mode owns its own navigation and repository-backed state.
struct ParentModeEntryView: View {
    @Environment(BoardRepository.self) private var repository
    @Environment(ModelingCoordinator.self) private var modelingCoordinator
    @Environment(ModelingScenarioRepository.self) private var scenarioRepository

    var body: some View {
        ParentModeView(
            repository: repository,
            modelingCoordinator: modelingCoordinator,
            scenarios: scenarioRepository.scenarios
        )
    }
}
