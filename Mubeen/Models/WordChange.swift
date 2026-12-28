import Foundation
import SwiftData

/// The caregiver's changes to one built-in word. Deleting it resets the word.
/// Points to the word by ID (no relationship). Not `.unique`, to follow CloudKit's rules,
/// so `BoardRepository` must look for an existing change before inserting one.
@Model
final class WordChange {
    var wordID: String = ""
    var text: String?  // nil = unchanged; never stores the built-in Arabic text
    @Attribute(.externalStorage) var picture: Data?
    @Attribute(.externalStorage) var recording: Data?
    var englishText: String?  // nil = unchanged
    var category: WordCategory?  // the folder the caregiver moved the word to; nil = its built-in one
    var categoryPosition: Int?  // position in that folder; nil when `category` is nil

    init(wordID: String) {
        self.wordID = wordID
    }
}
