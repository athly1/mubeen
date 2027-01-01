import Foundation
import Observation

@MainActor
@Observable
final class ParentModeViewModel {
    var isEditing = false
    var selectedWord: BoardWord?
    var isShowingAddWord = false
    var isShowingEditWord = false
    var isShowingDeleteConfirmation = false
    var isShowingGuide = false
    var isShowingVoiceSelection = false
    var isShowingSpeechLevelSelection = false
    /// Saved on the iPad, so it's still set the next time Parent Mode opens.
    var speechLevel: ParentSpeechLevel = ParentModeViewModel.savedSpeechLevel {
        didSet { UserDefaults.standard.set(speechLevel.rawValue, forKey: Self.speechLevelKey) }
    }
    private static let speechLevelKey = "speechLevel"
    private static var savedSpeechLevel: ParentSpeechLevel {
        UserDefaults.standard.string(forKey: speechLevelKey).flatMap(ParentSpeechLevel.init(rawValue:)) ?? .oneWord
    }
    var selectedVoice: ParentVoice?

    private let boardRepository: BoardRepository

    init(boardRepository: BoardRepository) {
        self.boardRepository = boardRepository
    }

    var repositoryForPresentation: BoardRepository {
        boardRepository
    }

    var words: [BoardWord] {
        boardRepository.mainBoardWords
    }

    var categories: [WordCategory] {
        WordCategory.folders.filter { !boardRepository.words(in: $0).isEmpty }
    }

    func words(in category: WordCategory) -> [BoardWord] {
        boardRepository.words(in: category)
    }

    func toggleEditingMode() {
        isEditing.toggle()
        if !isEditing {
            selectedWord = nil
        }
    }

    func showVoiceSelection() {
        isShowingVoiceSelection = true
    }

    func selectVoice(_ voice: ParentVoice) {
        selectedVoice = voice
        isShowingVoiceSelection = false
    }

    func showSpeechLevelSelection() {
        isShowingSpeechLevelSelection = true
    }

    func selectSpeechLevel(_ level: ParentSpeechLevel) {
        speechLevel = level
        isShowingSpeechLevelSelection = false
    }

    func showAddWord() {
        selectedWord = nil
        isShowingAddWord = true
    }

    func showEditWord(_ word: BoardWord) {
        selectedWord = word
        isShowingEditWord = true
    }

    func showDeleteConfirmation(for word: BoardWord) {
        guard word.isAdded || word.hasChanges else { return }
        selectedWord = word
        isShowingDeleteConfirmation = true
    }

    func deleteSelectedWord() {
        guard let selectedWord else { return }
        // If saving fails the repository undoes it, so the word stays on the board.
        try? boardRepository.deleteAddedWord(selectedWord.id)
        self.selectedWord = nil
        isShowingDeleteConfirmation = false
    }

    func resetSelectedWord() {
        guard let selectedWord else { return }
        try? boardRepository.reset(selectedWord.id)
        self.selectedWord = nil
        isShowingDeleteConfirmation = false
    }
}
