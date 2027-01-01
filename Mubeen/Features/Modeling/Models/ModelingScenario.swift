import Foundation

struct ModelingScenario: Codable, Identifiable, Equatable {
    /// What the parent models at one speech level: one word more than the child uses.
    struct LevelContent: Codable, Equatable {
        let instructionsAr: String
        /// The Arabic instructions with the girl's word forms (مبسوطة), when they differ. Optional in the JSON.
        let instructionsArGirl: String?
        let instructionsEn: String
        /// The words to tap, in order. The board numbers them 1, 2, 3…
        let targetWordIDs: [String]
    }

    let id: String
    let titleAr: String
    let titleEn: String
    let goalAr: String
    let goalEn: String
    /// Keyed by `ParentSpeechLevel.rawValue` (oneWord, twoWords, threeOrMore).
    let levels: [String: LevelContent]

    func title(for locale: Locale) -> String {
        isArabic(locale) ? titleAr : titleEn
    }

    func goal(for locale: Locale) -> String {
        isArabic(locale) ? goalAr : goalEn
    }

    /// The content for the child's level; a level missing from the JSON falls back to one word.
    func content(for level: ParentSpeechLevel) -> LevelContent? {
        levels[level.rawValue] ?? levels[ParentSpeechLevel.oneWord.rawValue]
    }

    /// The words in quotes match the cards, which use the girl's forms when the girl voice is chosen.
    func instructions(for locale: Locale, voice: ChildVoice = .boy, level: ParentSpeechLevel) -> String {
        guard let content = content(for: level) else { return "" }
        guard isArabic(locale) else { return content.instructionsEn }
        return voice == .girl ? (content.instructionsArGirl ?? content.instructionsAr) : content.instructionsAr
    }

    func targetWordIDs(for level: ParentSpeechLevel) -> [String] {
        content(for: level)?.targetWordIDs ?? []
    }

    private func isArabic(_ locale: Locale) -> Bool {
        locale.identifier.lowercased().hasPrefix("ar")
    }
}
