import SwiftUI
import TipKit

// نصوص نصائح اللوحة. الشكل كله من نظام أبل.

private nonisolated var isArabic: Bool {
    Locale.current.language.languageCode?.identifier == "ar"
}

nonisolated struct TapWordTip: Tip {
    var title: Text { Text(isArabic ? "ابدأ بكلمة" : "Start with a word") }
    var message: Text? { Text(isArabic ? "اضغط على البطاقة لسماع الكلمة وإضافتها إلى الجملة" : "Tap a card to hear the word and add it to your sentence.") }
}

/// بعد "أبغى"، على بطاقة "موية".
nonisolated struct SecondWordTip: Tip {
    var title: Text { Text("أضف كلمة ثانية") }
    var message: Text? { Text("اضغط هنا لتكوّن جملة: أبغى موية") }
}

nonisolated struct SpeakTip: Tip {
    var title: Text { Text(isArabic ? "اسمع الجملة" : "Hear your sentence") }
    var message: Text? { Text(isArabic ? "اضغط هنا لسماع الجملة كاملة" : "Tap here to hear the whole sentence.") }
}

nonisolated struct FoldersTip: Tip {
    var title: Text { Text(isArabic ? "كلمات أكثر" : "More words") }
    var message: Text? { Text(isArabic ? "افتح المجلد لتجد كلمات أكثر" : "Open a category to find more words.") }
}

nonisolated struct HomeTip: Tip {
    var title: Text { Text(isArabic ? "الرجوع إلى اللوحة" : "Back to the board") }
    var message: Text? { Text(isArabic ? "اختر كلمة عشان ترجع تلقائيًا، أو اضغط هنا للرجوع." : "Choose a word to return automatically, or tap here to go back.") }
}
