//
//  BoardRepository.swift
//
//
//  Created by Taraf Aldriweesh on 23/12/2026.
//

import Foundation
import Observation
import SwiftData
import UIKit

/// The single source of words for the whole app.
///
/// How to use it in a view:
/// ```
/// @Environment(BoardRepository.self) private var repository
/// ForEach(repository.mainBoardWords) { word in ... }
/// ```
/// Never keep your own copy of `words`; read it from here so changes show everywhere.
/// Built-in words come from words.json; the caregiver's changes and added words are
/// saved in SwiftData and applied on top. Only this class touches `ModelContext`.
@MainActor
@Observable
final class BoardRepository {
    /// Every tile, ready to show. Only this class changes it, after each save.
    private(set) var words: [BoardWord] = []

    /// Tiles on the main board, in their fixed order.
    var mainBoardWords: [BoardWord] {
        words
            .filter { $0.mainBoardPosition != nil }
            .sorted { ($0.mainBoardPosition ?? 0) < ($1.mainBoardPosition ?? 0) }
    }

    /// Tiles in one category, in their fixed order. Added words come after built-in ones.
    func words(in category: WordCategory) -> [BoardWord] {
        words
            .filter { $0.category == category }
            .sorted { $0.categoryPosition < $1.categoryPosition }
    }

    private let context: ModelContext
    private let builtInWords: [Word]

    init(context: ModelContext) {
        self.context = context
        builtInWords = Self.loadBuiltInWords()
        rebuild()
    }

    // MARK: - Built-in words

    /// Saves a new text for a built-in word. Typing the built-in text again restores it,
    /// so its child voice clip plays again. A recording is kept; the screen asks about it.
    func changeText(of wordID: String, to text: String) throws {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let builtInText = builtInWords.first { $0.id == wordID }?.arabicText
        try updateChange(for: wordID) { $0.text = (text.isEmpty || text == builtInText) ? nil : text }
    }

    /// Saves the caregiver's photo for a built-in word; nil goes back to the bundled picture.
    func changePicture(of wordID: String, to imageData: Data?) throws {
        let picture = imageData.map(Self.shrunk)
        try updateChange(for: wordID) { $0.picture = picture }
    }

    /// Saves the caregiver's recording for a built-in word; nil goes back to the child voice.
    func changeRecording(of wordID: String, to recording: Data?) throws {
        try updateChange(for: wordID) { $0.recording = recording }
    }

    /// Saves everything on the ParentMode edit screen for a built-in word, in one go.
    /// Whatever matches the built-in word is stored as "unchanged".
    /// Moving it to another folder puts it at the end there; its place on the main board doesn't move.
    func updateBuiltInWord(
        _ wordID: String, text: String, englishText: String, category: WordCategory, picture: Data?, recording: Data?
    ) throws {
        guard let builtIn = builtInWords.first(where: { $0.id == wordID }),
              let current = words.first(where: { $0.id == wordID }) else { return }
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let english = Self.english(englishText, for: text)
        let newPosition = nextPosition(in: category)
        try updateChange(for: wordID) { change in
            change.text = (text.isEmpty || text == builtIn.arabicText) ? nil : text
            change.englishText = (english == builtIn.englishText || english == builtIn.arabicText) ? nil : english
            if picture != change.picture { change.picture = picture.map(Self.shrunk) }
            change.recording = recording
            if category == builtIn.category {
                change.category = nil
                change.categoryPosition = nil
            } else if category != current.category {
                change.category = category
                change.categoryPosition = newPosition
            }
        }
    }

    /// Removes every change to a built-in word.
    func reset(_ wordID: String) throws {
        try fetchChanges(for: wordID).forEach(context.delete)
        try save()
    }

    // MARK: - Added words

    /// Adds a word at the end of its category. It needs the Arabic or the English text; the picture is optional.
    /// A word typed only in English shows that text in both languages.
    func addWord(
        text: String, englishText: String = "", category: WordCategory, picture: Data?, recording: Data?
    ) throws {
        let text = Self.shownText(text, english: englishText)
        let word = AddedWord(
            text: text,
            category: category,
            picture: picture.map(Self.shrunk),
            position: nextPosition(in: category)
        )
        word.englishText = Self.english(englishText, for: text)
        word.recording = recording
        context.insert(word)
        try save()
    }

    /// Saves edits to an added word. Moving it to another category puts it at the end there.
    func editAddedWord(
        _ id: String, text: String, englishText: String = "", category: WordCategory, picture: Data?, recording: Data?
    ) throws {
        let text = Self.shownText(text, english: englishText)
        guard let word = try fetchAddedWord(id) else { return }
        if word.category != category {
            word.position = nextPosition(in: category)
            word.category = category
        }
        word.text = text
        word.englishText = Self.english(englishText, for: text)
        if picture != word.picture { word.picture = picture.map(Self.shrunk) }
        word.recording = recording
        try save()
    }

    /// Deletes an added word. The screen confirms first. Other words don't move.
    func deleteAddedWord(_ id: String) throws {
        guard let word = try fetchAddedWord(id) else { return }
        context.delete(word)
        try save()
    }

    // MARK: - Saving

    /// Finds the word's change or makes one (no `.unique`, so look first), applies the edit,
    /// and deletes the change if nothing is left in it.
    private func updateChange(for wordID: String, _ edit: (WordChange) -> Void) throws {
        let change: WordChange
        if let existing = try fetchChanges(for: wordID).first {
            change = existing
        } else {
            change = WordChange(wordID: wordID)
            context.insert(change)
        }
        edit(change)
        if change.text == nil, change.picture == nil, change.recording == nil,
           change.englishText == nil, change.category == nil {
            context.delete(change)
        }
        try save()
    }

    private func save() throws {
        do {
            try context.save()
        } catch {
            // Undo the unsaved edit so the board keeps showing what is really stored.
            context.rollback()
            throw error
        }
        rebuild()
    }

    private func fetchChanges(for wordID: String) throws -> [WordChange] {
        try context.fetch(FetchDescriptor<WordChange>(predicate: #Predicate { $0.wordID == wordID }))
    }

    private func fetchAddedWord(_ id: String) throws -> AddedWord? {
        try context.fetch(FetchDescriptor<AddedWord>(predicate: #Predicate { $0.id == id })).first
    }

    /// The highest position in the category, counting built-in and added words, plus 1.
    /// Counting only added words would put the first one on top of a built-in word.
    private func nextPosition(in category: WordCategory) -> Int {
        (words(in: category).map(\.categoryPosition).max() ?? -1) + 1
    }

    /// The main text of an added word: the Arabic, or the English if no Arabic was typed.
    private static func shownText(_ text: String, english: String) -> String {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty ? english.trimmingCharacters(in: .whitespacesAndNewlines) : text
    }

    /// The English text to store, or nil if it's empty or only repeats the Arabic text.
    private static func english(_ englishText: String, for text: String) -> String? {
        let english = englishText.trimmingCharacters(in: .whitespacesAndNewlines)
        return (english.isEmpty || english == text) ? nil : english
    }

    // MARK: - Building tiles

    /// Rebuilds every tile from words.json plus what is saved.
    private func rebuild() {
        let changes = (try? context.fetch(FetchDescriptor<WordChange>())) ?? []
        let added = (try? context.fetch(FetchDescriptor<AddedWord>())) ?? []
        // If an old copy left two changes for one word, use the first.
        let changeByID = Dictionary(changes.map { ($0.wordID, $0) }, uniquingKeysWith: { first, _ in first })
        words = builtInWords.map { Self.boardWord(from: $0, change: changeByID[$0.id]) } + added.map(Self.boardWord)
    }

    private static func boardWord(from word: Word, change: WordChange?) -> BoardWord {
        let changedText = change?.text
        return BoardWord(
            id: word.id,
            arabicText: changedText ?? word.arabicText,
            // Typed text shows exactly as typed in both languages, unless they also typed English.
            englishText: change?.englishText ?? changedText ?? word.englishText ?? word.arabicText,
            category: change?.category ?? word.category,
            mainBoardPosition: word.mainBoardPosition,
            categoryPosition: change?.categoryPosition ?? word.categoryPosition,
            picture: change?.picture,
            recording: change?.recording,
            isAdded: false,
            hasChangedText: changedText != nil,
            hasChangedEnglishText: change?.englishText != nil,
            hasChanges: change != nil
        )
    }

    private static func boardWord(from word: AddedWord) -> BoardWord {
        BoardWord(
            id: word.id,
            arabicText: word.text,
            englishText: word.englishText ?? word.text,
            category: word.category,
            mainBoardPosition: nil,
            categoryPosition: word.position,
            picture: word.picture,
            recording: word.recording,
            isAdded: true,
            hasChangedText: false,
            hasChanges: false
        )
    }

    /// Shrinks a photo so a few hundred words don't fill the iPad. Returns the original if it can't be read.
    private static func shrunk(_ imageData: Data) -> Data {
        let maxSide: CGFloat = 800
        guard let image = UIImage(data: imageData) else { return imageData }
        let scale = min(1, maxSide / max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        return image.preparingThumbnail(of: size)?.jpegData(compressionQuality: 0.8) ?? imageData
    }

    /// Reads words.json from the app bundle.
    private static func loadBuiltInWords() -> [Word] {
        guard let url = Bundle.main.url(forResource: "words", withExtension: "json") else {
            assertionFailure("words.json is missing from the app bundle")
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([Word].self, from: data)
        } catch {
            // A typo in words.json stops the app here while developing, so it's caught before release.
            assertionFailure("words.json could not be read: \(error)")
            return []
        }
    }
}

// Not DEBUG-only: #Preview blocks are compiled in Release too. Its store is only made if a preview calls it.
extension BoardRepository {
    /// For previews: the built-in words and an empty store that is never written to disk.
    static func preview() -> BoardRepository {
        BoardRepository(context: previewContainer.mainContext)
    }

    private static let previewContainer: ModelContainer = {
        do {
            return try ModelContainer(
                for: WordChange.self, AddedWord.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
        } catch {
            fatalError("Could not create the preview store: \(error)")
        }
    }()
}
