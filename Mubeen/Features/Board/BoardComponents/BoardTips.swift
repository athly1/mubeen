import SwiftUI
import TipKit

// نصوص نصائح اللوحة. الشكل كله من نظام أبل.

nonisolated struct TapWordTip: Tip {
    var title: Text { Text("ابدؤوا بكلمة") }
    var message: Text? { Text("اضغطوا على البطاقة لسماع الكلمة وإضافتها للجملة") }
}

nonisolated struct SpeakTip: Tip {
    var title: Text { Text("اسمعوا الجملة") }
    var message: Text? { Text("اضغطوا هنا لسماع الجملة كاملة") }
}

nonisolated struct FoldersTip: Tip {
    var title: Text { Text("كلمات أكثر") }
    var message: Text? { Text("داخل كل مجلد كلمات أكثر") }
}

nonisolated struct HomeTip: Tip {
    var title: Text { Text("الرجوع للوحة") }
    var message: Text? { Text("اضغطوا هنا للرجوع إلى اللوحة الرئيسية") }
}
