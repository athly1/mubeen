import SwiftUI
import TipKit

// نصوص نصائح وضع الوالدين. الشكل كله من نظام أبل.

/// على زر الوالدين في اللوحة، بعد نصيحة البيت.
nonisolated struct ParentModeTip: Tip {
    var title: Text { Text(isTipArabic ? "وضع الوالدين" : "Parent Mode") }
    var message: Text? { Text(isTipArabic ? "أضف الكلمات وعدّلها، وتعلّم النمذجة: كيف تستخدم اللوحة أمام طفلك ليتعلم منك" : "Add and edit words, and learn modeling: using the board in front of your child so they learn from you.") }
}

nonisolated struct AddWordTip: Tip {
    var title: Text { Text(isTipArabic ? "أضف كلمة" : "Add a word") }
    var message: Text? { Text(isTipArabic ? "أضف كلمة جديدة بصورة وصوت من عندك" : "Add a new word with your own picture and voice.") }
}

nonisolated struct EditWordTip: Tip {
    var title: Text { Text(isTipArabic ? "عدّل الكلمات" : "Edit words") }
    var message: Text? { Text(isTipArabic ? "اضغط هنا لتبدأ التعديل" : "Tap here to start editing.") }
}

/// بعد الضغط على زر التعديل.
nonisolated struct PickWordTip: Tip {
    var title: Text { Text(isTipArabic ? "اختر كلمة" : "Choose a word") }
    var message: Text? { Text(isTipArabic ? "اضغط على أي كلمة لتعديلها. جرّب هذه" : "Tap any word to edit it. Try this one.") }
}

nonisolated struct GuideTip: Tip {
    var title: Text { Text(isTipArabic ? "دليل التواصل" : "Communication guide") }
    var message: Text? { Text(isTipArabic ? "تعلّم النمذجة بخطوات بسيطة ومواقف يومية تتدرب عليها مع طفلك" : "Learn modeling with simple steps and everyday situations to practice with your child.") }
}

extension View {
    /// يعلّم الزر كمكان لنصيحة، عشان تطلع عنده ويأشر سهمها عليه.
    @ViewBuilder
    func tipSpot(_ spot: TipSpot, isOn: Bool = true) -> some View {
        if isOn {
            tipAnchor(spot)
                .anchorPreference(key: TipSpotKey.self, value: .bounds) { [spot: $0] }
        } else {
            self
        }
    }
}

/// محتوى الفقاعة حسب اتجاه اللغة: العنوان والنص، وتحتهم زر "التالي".
/// الفقاعة والسهم يرسمها TipView نفسه.
struct ArabicTipStyle: TipViewStyle {
    let nextTitle: String
    let onNext: () -> Void

    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                configuration.title?
                    .font(.headline)
                configuration.message?
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.leading)

            Button(action: onNext) {
                Text(nextTitle)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(Color(white: 0.12), in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .environment(\.layoutDirection, isTipArabic ? .rightToLeft : .leftToRight)
    }
}

/// يظلل الشاشة كلها إلا الزر اللي عليه النصيحة.
/// الضغط يوصل للزر المضاء بس، وباقي الشاشة ما تستجيب.
struct TipSpotlight: View {
    let target: CGRect

    var body: some View {
        let path = Path { path in
            // أكبر من الشاشة، عشان يغطي أطرافها بعد
            path.addRect(CGRect(x: -2000, y: -2000, width: 6000, height: 6000))
            path.addRoundedRect(
                in: target.insetBy(dx: -6, dy: -6),
                cornerSize: CGSize(width: 18, height: 18)
            )
        }
        path
            .fill(Color.black.opacity(0.55), style: FillStyle(eoFill: true))
            .contentShape(path, eoFill: true)
            .onTapGesture {}
            .accessibilityHidden(true)
    }
}

/// فقاعة أبل (TipView) عند الزر: تحته، أو فوقه، أو جنبه.
struct TipBubble: View {
    enum Placement {
        case below, above, beside
    }

    let tip: any Tip
    let spot: TipSpot
    let target: CGRect
    let size: CGSize
    let placement: Placement
    let nextTitle: String
    let onNext: () -> Void

    private let width: CGFloat = 260

    // ما تطلع الفقاعة برا الشاشة
    private var centeredX: CGFloat {
        min(max(target.midX - width / 2, 8), size.width - width - 8)
    }

    var body: some View {
        switch placement {
        case .below:
            bubble(arrow: .top)
                .offset(x: centeredX, y: target.maxY + 10)
        case .above:
            bubble(arrow: .bottom)
                .frame(height: max(0, target.minY - 10), alignment: .bottom)
                .offset(x: centeredX)
        case .beside:
            // الزر يسار الشاشة: الفقاعة يمينه وسهمها يسار. والعكس صحيح.
            let isOnLeft = target.midX < size.width / 2
            bubble(arrow: isOnLeft ? .leading : .trailing)
                .position(
                    x: isOnLeft ? target.maxX + 10 + width / 2 : target.minX - 10 - width / 2,
                    y: min(max(target.midY, 100), size.height - 100)
                )
        }
    }

    private func bubble(arrow: Edge) -> some View {
        TipView(tip, arrowEdge: arrow, anchorID: spot)
            .tipViewStyle(ArabicTipStyle(nextTitle: nextTitle, onNext: onNext))
            .tipBackground(Color.white)
            .environment(\.layoutDirection, .leftToRight)
            .fixedSize(horizontal: false, vertical: true)
            .frame(width: width)
    }
}
