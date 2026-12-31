import Foundation

/// لغة التطبيق اللي يختارها الأهل من التفضيلات.
enum AppLanguage: String, CaseIterable, Identifiable {
    case arabic = "ar"
    case english = "en"

    var id: String { rawValue }

    /// اسم اللغة مكتوب بنفسها، عشان يعرفها كل شخص بلغته.
    var name: String {
        switch self {
        case .arabic: return "العربية"
        case .english: return "English"
        }
    }

    /// مكتوبة باللغة اللي اختارها، لأنه أكيد يفهمها.
    var restartMessage: String {
        switch self {
        case .arabic: return "أغلق التطبيق وافتحه من جديد لتتغير اللغة."
        case .english: return "Close the app and open it again to change the language."
        }
    }

    /// اللغة الطالعة الحين على الشاشة.
    static var current: AppLanguage {
        matching(Bundle.main.preferredLocalizations.first)
    }

    /// آخر لغة انحفظت. تختلف عن `current` لين ينفتح التطبيق من جديد.
    static var saved: AppLanguage {
        matching(UserDefaults.standard.stringArray(forKey: "AppleLanguages")?.first)
    }

    /// يحفظ اللغة لهذا التطبيق بس. لغة الآيباد ما تتغير.
    func save() {
        UserDefaults.standard.set([rawValue], forKey: "AppleLanguages")
    }

    private static func matching(_ identifier: String?) -> AppLanguage {
        identifier?.hasPrefix("ar") == true ? .arabic : .english
    }
}
