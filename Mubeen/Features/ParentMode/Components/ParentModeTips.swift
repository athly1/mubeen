import SwiftUI
import TipKit

// نصوص نصائح وضع الوالدين. الشكل كله من نظام أبل.

/// على زر الوالدين في اللوحة، بعد نصيحة البيت.
nonisolated struct ParentModeTip: Tip {
    var title: Text { Text("وضع الوالدين") }
    var message: Text? { Text("أضف الكلمات وعدّلها، وتعلّم النمذجة: كيف تستخدم اللوحة أمام طفلك ليتعلم منك") }
}

nonisolated struct AddWordTip: Tip {
    var title: Text { Text("أضف كلمة") }
    var message: Text? { Text("أضف كلمة جديدة بصورة وصوت من عندك") }
}

nonisolated struct EditWordTip: Tip {
    var title: Text { Text("عدّل الكلمات") }
    var message: Text? { Text("اضغط هنا لتبدأ التعديل") }
}

/// بعد الضغط على زر التعديل.
nonisolated struct PickWordTip: Tip {
    var title: Text { Text("اختر كلمة") }
    var message: Text? { Text("اضغط على الكلمة التي تريد تعديلها") }
}

nonisolated struct GuideTip: Tip {
    var title: Text { Text("دليل التواصل") }
    var message: Text? { Text("تعلّم النمذجة بخطوات بسيطة ومواقف يومية تتدرب عليها مع طفلك") }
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

/// ترتيب المحتوى داخل الفقاعة من اليمين لليسار: العنوان والنص، ثم زر الإغلاق.
/// الفقاعة والسهم والظل يرسمها TipView نفسه مرة وحدة.
struct ArabicTipStyle: TipViewStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                configuration.title?
                    .font(.headline)
                configuration.message?
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                configuration.tip.invalidate(reason: .tipClosed)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 26, height: 26)
                    .background(Color.black.opacity(0.08), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("إغلاق")
        }
        .padding(16)
        .environment(\.layoutDirection, .rightToLeft)
    }
}

/// فقاعة أبل الجاهزة (TipView)، تحت الزر أو جنبه. ما تحجز الضغطات عن باقي الشاشة.
struct TipBubble<Content: Tip>: View {
    let tip: Content
    let spot: TipSpot
    let target: CGRect
    let size: CGSize
    var isBeside = false

    private let width: CGFloat = 260

    var body: some View {
        if isBeside {
            // الزر يسار الشاشة: الفقاعة يمينه وسهمها يسار. والعكس صحيح.
            let isOnLeft = target.midX < size.width / 2
            bubble(arrow: isOnLeft ? .leading : .trailing)
                .position(
                    x: isOnLeft ? target.maxX + 6 + width / 2 : target.minX - 6 - width / 2,
                    y: max(target.midY, 64)
                )
        } else {
            bubble(arrow: .top)
                .offset(
                    x: min(max(target.midX - width / 2, 8), size.width - width - 8),
                    y: target.maxY + 4
                )
        }
    }

    private func bubble(arrow: Edge) -> some View {
        TipView(tip, arrowEdge: arrow, anchorID: spot)
            .tipViewStyle(ArabicTipStyle())
            .tipBackground(Color.white)
            .environment(\.layoutDirection, .leftToRight)
            .shadow(color: .black.opacity(0.2), radius: 10, y: 3)
            .fixedSize(horizontal: false, vertical: true)
            .frame(width: width)
    }
}
