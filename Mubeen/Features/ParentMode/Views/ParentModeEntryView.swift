import SwiftUI

/// Stable integration point for app navigation.
///
/// The Main Board can present this view whenever its parent-mode action is
/// invoked; Parent Mode owns its own navigation and repository-backed state.
struct ParentModeEntryView: View {
    @Environment(BoardRepository.self) private var repository

    var body: some View {
        ParentModeView(repository: repository)
    }
}
