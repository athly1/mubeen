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

    func instructions(for locale: Locale) -> String {
        isArabic(locale) ? instructionsAr : instructionsEn
    }

    private func isArabic(_ locale: Locale) -> Bool {
        locale.identifier.lowercased().hasPrefix("ar")
    }
}
