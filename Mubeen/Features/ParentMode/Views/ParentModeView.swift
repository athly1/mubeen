import SwiftUI
import TipKit

/// Parent Mode's sidebar. It sits beside the real board (BoardView), so the caregiver
/// edits the same tiles the child uses: nothing opens on top of the board.
/// Add, edit, delete and the guide open as screens from here; Exit turns Parent Mode off.
struct ParentModeView: View {
    @Bindable var viewModel: ParentModeViewModel
    /// Moves the tips on (BoardView owns them, so they can also point at the board's tiles).
    let finishTip: (any Tip) -> Void
    let onExit: () -> Void
    // Optional, so previews work without them.
    @Environment(ModelingCoordinator.self) private var modelingCoordinator: ModelingCoordinator?
    @Environment(ModelingScenarioRepository.self) private var scenarioRepository: ModelingScenarioRepository?

    var body: some View {
        ParentModeToolbar(
            isEditing: viewModel.isEditing,
            speechLevel: viewModel.speechLevel,
            isVoiceSelected: viewModel.isShowingVoiceSelection,
            isSpeechLevelSelected: viewModel.isShowingSpeechLevelSelection,
            onAddWord: {
                finishTip(AddWordTip())
                viewModel.showAddWord()
            },
            onToggleEditing: {
                // "Done" without picking a word skips the "pick a word" tip.
                finishTip(viewModel.isEditing ? PickWordTip() : EditWordTip())
                viewModel.toggleEditingMode()
            },
            onVoice: viewModel.showVoiceSelection,
            onSpeechLevel: viewModel.showSpeechLevelSelection,
            onGuide: {
                finishTip(GuideTip())
                viewModel.isShowingGuide = true
            },
            onExit: onExit
        )
        // يبدأ الشريط من أول صف البطاقات، وينتهي مع آخر صف (المجلدات)
        .padding(.top, 87)
        .padding(.bottom, 27)
        .padding(.leading, 4)
        .frame(maxHeight: .infinity, alignment: .top)
        .sheet(isPresented: $viewModel.isShowingAddWord) {
            AddWordView(repository: viewModel.repositoryForPresentation)
        }
        .sheet(isPresented: $viewModel.isShowingEditWord) {
            if let word = viewModel.selectedWord {
                EditWordView(repository: viewModel.repositoryForPresentation, word: word)
            }
        }
        .fullScreenCover(isPresented: $viewModel.isShowingGuide) {
            ParentModeGuideView(
                scenarios: scenarioRepository?.scenarios ?? [],
                onClose: { viewModel.isShowingGuide = false },
                onStartModeling: startModeling
            )
        }
        .sheet(isPresented: $viewModel.isShowingDeleteConfirmation) {
            if let word = viewModel.selectedWord {
                DeleteConfirmationView(
                    word: word,
                    onDelete: viewModel.deleteSelectedWord,
                    onReset: viewModel.resetSelectedWord,
                    onCancel: {
                        viewModel.isShowingDeleteConfirmation = false
                        viewModel.selectedWord = nil
                    }
                )
                .presentationSizing(.fitted)
                .presentationBackground(AppColors.white)
            }
        }
    }

    /// Practice runs on the child's board, so Parent Mode closes.
    private func startModeling(_ scenario: ModelingScenario) {
        modelingCoordinator?.start(scenario)
        viewModel.isShowingGuide = false
        onExit()
    }
}

/// The preferences (voice and language) and level choices. They dim the whole board, so BoardView shows them on top of everything.
struct ParentModeChoiceOverlays: View {
    let viewModel: ParentModeViewModel
    @AppStorage("childVoice") private var childVoice: ChildVoice = .boy

    var body: some View {
        if viewModel.isShowingVoiceSelection {
            ParentModePreferencesOverlay(
                selectedVoice: viewModel.selectedVoice ?? (childVoice == .girl ? .girl : .boy),
                onSelect: { voice in
                    viewModel.selectVoice(voice)
                    // The same boy/girl choice as the rest of the app.
                    childVoice = voice.childVoice
                },
                onDismiss: { viewModel.isShowingVoiceSelection = false }
            )
        }
        if viewModel.isShowingSpeechLevelSelection {
            ParentModeSpeechLevelSelectionOverlay(
                selectedLevel: viewModel.speechLevel,
                onSelect: viewModel.selectSpeechLevel,
                onDismiss: { viewModel.isShowingSpeechLevelSelection = false }
            )
        }
    }
}

#Preview {
    ParentModeView(viewModel: ParentModeViewModel(boardRepository: .preview()), finishTip: { _ in }, onExit: {})
        .environment(VoiceRecorder())
        .background(AppColors.mist)
}
