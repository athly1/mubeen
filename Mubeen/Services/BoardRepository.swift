import Foundation
import Observation

/// The single source of truth for board words.
///
/// Built-in words come from words.json. Caregiver changes and added words are
/// persisted in UserDefaults so every feature that holds this repository sees
/// the same current board.
@MainActor
@Observable
final class BoardRepository {
    private(set) var words: [BoardWord] = []

    private let persistenceKey = "mubeen.board.customizations.v1"
    private let userDefaults: UserDefaults
    private let builtInWords: [Word]
    private var customizations: [String: StoredWord]

    var mainBoardWords: [BoardWord] {
        words
            .filter { $0.mainBoardPosition != nil }
            .sorted { ($0.mainBoardPosition ?? 0) < ($1.mainBoardPosition ?? 0) }
    }

    var parentModeWords: [BoardWord] {
        words
            .filter { $0.mainBoardPosition != nil || $0.isAdded }
            .sorted {
                switch ($0.mainBoardPosition, $1.mainBoardPosition) {
                case let (left?, right?):
                    return left < right
                case (_?, nil):
                    return true
                case (nil, _?):
                    return false
                case (nil, nil):
                    return $0.categoryPosition < $1.categoryPosition
                }
            }
    }

    var addedWords: [BoardWord] {
        words.filter { $0.isAdded }.sorted { $0.categoryPosition < $1.categoryPosition }
    }

    func words(in category: WordCategory) -> [BoardWord] {
        words
            .filter { $0.category == category }
            .sorted { $0.categoryPosition < $1.categoryPosition }
    }

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        builtInWords = Self.loadBuiltInWords()
        customizations = Self.loadCustomizations(from: userDefaults, key: persistenceKey)
        rebuildWords()
    }

    func addWord(
        arabicText: String,
        englishText: String?,
        category: WordCategory,
        picture: Data?,
        recording: Data?
    ) {
        let trimmedArabic = arabicText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedArabic.isEmpty else { return }

        let id = "added_\(UUID().uuidString)"
        let nextPosition = (words(in: category).map(\.categoryPosition).max() ?? -1) + 1
        customizations[id] = StoredWord(
            id: id,
            arabicText: trimmedArabic,
            englishText: Self.normalizedEnglish(englishText, fallback: trimmedArabic),
            category: category,
            categoryPosition: nextPosition,
            picture: picture,
            recording: recording,
            isAdded: true
        )
        persistAndRebuild()
    }

    func updateWord(
        id: String,
        arabicText: String,
        englishText: String?,
        category: WordCategory,
        picture: Data?,
        recording: Data?
    ) {
        guard builtInWords.contains(where: { $0.id == id }) || customizations[id] != nil else { return }
        let trimmedArabic = arabicText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedArabic.isEmpty else { return }

        let old = customizations[id]
        let position = old?.categoryPosition ?? builtInWords.first(where: { $0.id == id })?.categoryPosition ?? 0
        customizations[id] = StoredWord(
            id: id,
            arabicText: trimmedArabic,
            englishText: Self.normalizedEnglish(englishText, fallback: trimmedArabic),
            category: category,
            categoryPosition: position,
            picture: picture,
            recording: recording,
            isAdded: old?.isAdded ?? false
        )
        persistAndRebuild()
    }

    func deleteWord(id: String) {
        guard customizations[id]?.isAdded == true else { return }
        customizations.removeValue(forKey: id)
        persistAndRebuild()
    }

    func resetWord(id: String) {
        guard builtInWords.contains(where: { $0.id == id }),
              customizations[id]?.isAdded == false else {
            return
        }
        customizations.removeValue(forKey: id)
        persistAndRebuild()
    }

    func moveWord(id: String, toCategoryPosition position: Int) {
        guard let word = words.first(where: { $0.id == id }) else { return }
        let categoryWords = words(in: word.category).filter { $0.id != id }
        let clampedPosition = min(max(position, 0), categoryWords.count)
        var ordered = categoryWords
        ordered.insert(word, at: clampedPosition)

        for (index, item) in ordered.enumerated() {
            let original = customizations[item.id]
            let builtIn = builtInWords.first(where: { $0.id == item.id })
            customizations[item.id] = StoredWord(
                id: item.id,
                arabicText: original?.arabicText ?? builtIn?.arabicText ?? item.arabicText,
                englishText: original?.englishText ?? builtIn?.englishText ?? item.englishText,
                category: item.category,
                categoryPosition: index,
                picture: original?.picture ?? item.picture,
                recording: original?.recording ?? item.recording,
                isAdded: original?.isAdded ?? item.isAdded
            )
        }
        persistAndRebuild()
    }

    private func persistAndRebuild() {
        saveCustomizations()
        rebuildWords()
    }

    private func rebuildWords() {
        let builtInBoardWords = builtInWords.map { word -> BoardWord in
            let customization = customizations[word.id]
            return BoardWord(
                id: word.id,
                arabicText: customization?.arabicText ?? word.arabicText,
                englishText: customization?.englishText ?? word.englishText ?? word.arabicText,
                category: customization?.category ?? word.category,
                mainBoardPosition: word.mainBoardPosition,
                categoryPosition: customization?.categoryPosition ?? word.categoryPosition,
                picture: customization?.picture,
                recording: customization?.recording,
                isAdded: false,
                hasChangedText: customization != nil
            )
        }

        let addedBoardWords = customizations.values
            .filter { $0.isAdded }
            .map { item -> BoardWord in
                BoardWord(
                    id: item.id,
                    arabicText: item.arabicText,
                    englishText: item.englishText,
                    category: item.category,
                    mainBoardPosition: nil,
                    categoryPosition: item.categoryPosition,
                    picture: item.picture,
                    recording: item.recording,
                    isAdded: true,
                    hasChangedText: true
                )
            }

        words = builtInBoardWords + addedBoardWords
    }

    private func saveCustomizations() {
        guard let data = try? JSONEncoder().encode(Array(customizations.values)) else { return }
        userDefaults.set(data, forKey: persistenceKey)
    }

    private static func loadCustomizations(from defaults: UserDefaults, key: String) -> [String: StoredWord] {
        guard let data = defaults.data(forKey: key),
              let stored = try? JSONDecoder().decode([StoredWord].self, from: data) else {
            return [:]
        }
        return Dictionary(uniqueKeysWithValues: stored.map { ($0.id, $0) })
    }

    private static func loadBuiltInWords() -> [Word] {
        guard let url = Bundle.main.url(forResource: "words", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let words = try? JSONDecoder().decode([Word].self, from: data) else {
            assertionFailure("words.json is missing or invalid")
            return []
        }
        return words
    }

    private static func normalizedEnglish(_ value: String?, fallback: String) -> String {
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? fallback : trimmed
    }

    private struct StoredWord: Codable {
        let id: String
        let arabicText: String
        let englishText: String
        let category: WordCategory
        let categoryPosition: Int
        let picture: Data?
        let recording: Data?
        let isAdded: Bool
    }
}
