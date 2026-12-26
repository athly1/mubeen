//
//  BoardRepository.swift
//
//
//  Created by Taraf Aldriweesh on 23/12/2026.
//

import Foundation
import Observation

/// The single source of words for the whole app.
///
/// How to use it in a view:
/// ```
/// @Environment(BoardRepository.self) private var repository
/// ForEach(repository.mainBoardWords) { word in ... }
/// ```
/// Never keep your own copy of `words`; read it from here so changes show everywhere.
///
/// shortcut: stub with built-in words only. Caregiver changes and added words (SwiftData) come next.
@MainActor
@Observable
final class BoardRepository {
    /// Every tile, ready to show. Only this class changes it.
    private(set) var words: [BoardWord] = []

    /// Tiles on the main board, in their fixed order.
    var mainBoardWords: [BoardWord] {
        words
            .filter { $0.mainBoardPosition != nil }
            .sorted { ($0.mainBoardPosition ?? 0) < ($1.mainBoardPosition ?? 0) }
    }

    /// Tiles in one category, in their fixed order.
    func words(in category: WordCategory) -> [BoardWord] {
        words
            .filter { $0.category == category }
            .sorted { $0.categoryPosition < $1.categoryPosition }
    }

    init() {
        words = Self.loadBuiltInWords().map(Self.boardWord)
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

    /// Turns a built-in word into a tile. No caregiver changes yet.
    private static func boardWord(from word: Word) -> BoardWord {
        BoardWord(
            id: word.id,
            arabicText: word.arabicText,
            englishText: word.englishText ?? word.arabicText,
            category: word.category,
            mainBoardPosition: word.mainBoardPosition,
            categoryPosition: word.categoryPosition,
            picture: nil,
            recording: nil,
            isAdded: false,
            hasChangedText: false
        )
    }
}
