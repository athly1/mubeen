import SwiftUI
import TipKit

// نصوص نصائح اللوحة. الشكل كله من نظام أبل.

/// لغة التطبيق الحالية. تستخدمها نصائح وضع الوالدين بعد.
nonisolated var isTipArabic: Bool {
    Locale.current.language.languageCode?.identifier == "ar"
}

nonisolated struct TapWordTip: Tip {
    var title: Text { Text(isTipArabic ? "ابدأ بكلمة" : "Start with a word") }
    var message: Text? { Text(isTipArabic ? "اضغط على البطاقة لسماع الكلمة وإضافتها إلى الجملة" : "Tap a card to hear the word and add it to your sentence.") }
}

/// بعد "أبغى"، على بطاقة "موية".
nonisolated struct SecondWordTip: Tip {
    var title: Text { Text(isTipArabic ? "أضف كلمة ثانية" : "Add a second word") }
    var message: Text? { Text(isTipArabic ? "اضغط هنا لتكوّن جملة: أبغى موية" : "Tap here to make a sentence: want water.") }
}

nonisolated struct SpeakTip: Tip {
    var title: Text { Text(isTipArabic ? "اسمع الجملة" : "Hear your sentence") }
    var message: Text? { Text(isTipArabic ? "اضغط هنا لسماع الجملة كاملة" : "Tap here to hear the whole sentence.") }
}

nonisolated struct FoldersTip: Tip {
    var title: Text { Text(isTipArabic ? "كلمات أكثر" : "More words") }
    var message: Text? { Text(isTipArabic ? "افتح المجلد لتجد كلمات أكثر" : "Open a category to find more words.") }
}

nonisolated struct HomeTip: Tip {
    var title: Text { Text(isTipArabic ? "الرجوع إلى اللوحة" : "Back to the board") }
    var message: Text? { Text(isTipArabic ? "ترجع اللوحة تلقائيًا بعد اختيار كلمة، ويمكنك الضغط هنا للرجوع" : "The board returns by itself after you choose a word. You can also tap here.") }
}
