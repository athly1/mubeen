import Foundation
import Observation

@MainActor
@Observable
final class WordEditorViewModel {
    var form: WordFormData
    var validationMessage: String?

    let editingWordID: String?
    private let repository: BoardRepository

    init(repository: BoardRepository, word: BoardWord? = nil) {
        self.repository = repository
        editingWordID = word?.id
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

        if let editingWordID {
            repository.updateWord(
                id: editingWordID,
                arabicText: form.arabicText,
                englishText: form.englishText,
                category: form.category,
                picture: form.picture,
                recording: form.recording
            )
        } else {
            repository.addWord(
                arabicText: form.arabicText,
                englishText: form.englishText,
                category: form.category,
                picture: form.picture,
                recording: form.recording
            )
        }
        validationMessage = nil
        return true
    }
}
