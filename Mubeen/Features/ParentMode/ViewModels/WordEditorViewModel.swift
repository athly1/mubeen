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
        // An added word typed only in English is stored with its English text in both; show it once, in the English field.
        let isEnglishOnly = word.map { $0.isAdded && $0.arabicText == $0.englishText && !Self.hasArabic($0.arabicText) } ?? false
        form = WordFormData(
            arabicText: isEnglishOnly ? "" : word?.arabicText ?? "",
            englishText: word?.englishText ?? "",
            category: word?.category ?? .feelings,
            picture: word?.picture,
            recording: word?.recording
        )
    }

    var isEditing: Bool {
        editingWordID != nil
    }

    private static func hasArabic(_ text: String) -> Bool {
        text.unicodeScalars.contains { (0x0600...0x06FF).contains($0.value) }
    }

    /// Either language is enough: the caregiver writes the word in the language they use.
    func save() -> Bool {
        let isBlank = { (text: String) in text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        guard !isBlank(form.arabicText) || !isBlank(form.englishText) else {
            validationMessage = String(localized: "Write the word first")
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
