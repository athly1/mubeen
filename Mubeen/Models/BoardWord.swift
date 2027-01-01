//
//  BoardWord.swift
//
//
//  Created by Taraf Aldriweesh on 23/12/2026.
//

import Foundation

/// One tile on the board: a built-in word with the caregiver's changes, or an added word.
/// Built by `BoardRepository`, never saved.
struct BoardWord: Identifiable {
    let id: String
    let arabicText: String
    let englishText: String  // already falls back to the Arabic text when there's no English
    let category: WordCategory
    let mainBoardPosition: Int?  // nil = not on the main board (always nil for added words)
    let categoryPosition: Int
    let picture: Data?  // caregiver's photo; nil = use the bundled picture named `id`
    let recording: Data?  // caregiver's recording; plays instead of the child voice
    let isAdded: Bool  // added words can be deleted; built-in words can only be reset
    let hasChangedText: Bool  // the bundled child voice clip only plays if this is false
    var hasChangedEnglishText = false  // the bundled English clip only plays if this is false
    let hasChanges: Bool  // a built-in word with any saved change (text, picture, recording or category), so it can be reset
}
