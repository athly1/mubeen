import Foundation

/// A board tile assembled by BoardRepository from bundled words and caregiver changes.
struct BoardWord: Identifiable {
    let id: String
    let arabicText: String
    let englishText: String
    let category: WordCategory
    let mainBoardPosition: Int?
    let categoryPosition: Int
    let picture: Data?
    let recording: Data?
    let isAdded: Bool
    let hasChangedText: Bool
}
