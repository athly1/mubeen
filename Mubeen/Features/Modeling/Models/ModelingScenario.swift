import Foundation

struct ModelingScenario: Codable, Identifiable, Equatable {
    let id: String
    let titleAr: String
    let titleEn: String
    let descriptionAr: String
    let descriptionEn: String
    let goalAr: String
    let goalEn: String
    let instructionsAr: String
    let instructionsEn: String
    /// The Arabic instructions with the girl's word forms (مبسوطة), when they differ. Optional in the JSON.
    let instructionsArGirl: String?
    let targetWordIDs: [String]

    func title(for locale: Locale) -> String {
        isArabic(locale) ? titleAr : titleEn
    }

    func description(for locale: Locale) -> String {
        isArabic(locale) ? descriptionAr : descriptionEn
    }

    func goal(for locale: Locale) -> String {
        isArabic(locale) ? goalAr : goalEn
    }

    /// The words in quotes match the cards, which use the girl's forms when the girl voice is chosen.
    func instructions(for locale: Locale, voice: ChildVoice = .boy) -> String {
        guard isArabic(locale) else { return instructionsEn }
        return voice == .girl ? (instructionsArGirl ?? instructionsAr) : instructionsAr
    }

    private func isArabic(_ locale: Locale) -> Bool {
        locale.identifier.lowercased().hasPrefix("ar")
    }
}
