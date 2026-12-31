import Foundation
import SwiftData

/// A word the caregiver made. Shows only in its category, never on the main board.
/// Defaults on every attribute follow CloudKit's rules; the edit screen makes text,
/// category and picture required.
@Model
final class AddedWord {
    var id: String = UUID().uuidString
    var text: String = ""
    var englishText: String?  // optional; nil = show `text`
    var category: WordCategory = WordCategory.feelings
    @Attribute(.externalStorage) var picture: Data?
    @Attribute(.externalStorage) var recording: Data?
    var position: Int = 0  // position in its category, after every built-in word

    init(text: String, category: WordCategory, picture: Data?, position: Int) {
        self.id = UUID().uuidString
        self.text = text
        self.category = category
        self.picture = picture
        self.position = position
    }
}
