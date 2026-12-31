import SwiftUI
import TipKit

// نصوص نصائح اللوحة. الشكل كله من نظام أبل.

nonisolated struct TapWordTip: Tip {
    var title: Text { Text("ابدأ بكلمة") }
    var message: Text? { Text("اضغط على البطاقة لسماع الكلمة وإضافتها إلى الجملة") }
}

/// بعد "أبغى"، على بطاقة "موية".
nonisolated struct SecondWordTip: Tip {
    var title: Text { Text("أضف كلمة ثانية") }
    var message: Text? { Text("اضغط هنا لتكوّن جملة: أبغى موية") }
}

nonisolated struct SpeakTip: Tip {
    var title: Text { Text("اسمع الجملة") }
    var message: Text? { Text("اضغط هنا لسماع الجملة كاملة") }
}

nonisolated struct FoldersTip: Tip {
    var title: Text { Text("كلمات أكثر") }
    var message: Text? { Text("افتح المجلد لتجد كلمات أكثر") }
}

nonisolated struct HomeTip: Tip {
    var title: Text { Text("الرجوع إلى اللوحة") }
    var message: Text? { Text("اضغط هنا للرجوع إلى اللوحة الرئيسية") }
}
