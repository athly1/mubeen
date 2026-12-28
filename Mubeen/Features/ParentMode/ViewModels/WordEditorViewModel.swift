import Foundation
import Observation

@MainActor
@Observable
final class WordEditorViewModel {
    var form: WordFormData
    var validationMessage: String?

    let editingWordID: String?
    /// The folders to choose from. A word that has no folder also offers "Main board", so it can stay as it is.
    let categories: [WordCategory]
    private let isAddedWord: Bool
    private let repository: BoardRepository

    init(repository: BoardRepository, word: BoardWord? = nil) {
        self.repository = repository
        editingWordID = word?.id
        isAddedWord = word?.isAdded ?? false
        categories = word?.category == .core ? WordCategory.allCases : WordCategory.folders
        form = WordFormData(
            arabicText: word?.arabicText ?? "",
            englishText: word?.englishText ?? "",
            category: word?.category ?? .feelings,
            picture: word?.picture,
            recording: word?.recording
        )
    }

    var isEditing: Bool {
        editingWordID != nil
    }

    func save() -> Bool {
        guard !form.arabicText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            validationMessage = String(localized: "Enter the Arabic word first")
            return false
        }

        do {
            if let editingWordID, isAddedWord {
                try repository.editAddedWord(
                    editingWordID,
                    text: form.arabicText,
                    englishText: form.englishText,
                    category: form.category,
                    picture: form.picture,
                    recording: form.recording
                )
            } else if let editingWordID {
                try repository.updateBuiltInWord(
                    editingWordID,
                    text: form.arabicText,
                    englishText: form.englishText,
                    category: form.category,
                    picture: form.picture,
                    recording: form.recording
                )
            } else {
                try repository.addWord(
                    text: form.arabicText,
                    englishText: form.englishText,
                    category: form.category,
                    picture: form.picture,
                    recording: form.recording
                )
            }
        } catch {
            validationMessage = String(localized: "Couldn't save the word. Try again.")
            return false
        }
        validationMessage = nil
        return true
    }
}
