import SwiftUI

struct OnboardingView: View {
    let viewModel: OnboardingViewModel
    @Environment(\.layoutDirection) private var layoutDirection

    var body: some View {
        GeometryReader { geo in
           
            if geo.size.height > geo.size.width {
                // واقف: الرسمة فوق والنص تحت
                VStack(spacing: 0) {
                    OnboardingArt(scale: geo.size.width / 820, isPortrait: true)
                    textColumn(isPortrait: true)
                }
            } else {
                // بالعرض: مثل ما كان
                HStack(spacing: 60) {
                    textColumn(isPortrait: false)
                    OnboardingArt(scale: geo.size.height / 820, isPortrait: false)
                }
            }
        }
        .background(Color(red: 254/255, green: 253/255, blue: 254/255))
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .gesture(swipe)
    }

    // MARK: - النصوص والزر
    private func textColumn(isPortrait: Bool) -> some View {
        let page = viewModel.pages[viewModel.currentPage]

        return VStack(alignment: .leading, spacing: 0) {
            pageIndicator

            VStack(alignment: .leading, spacing: 32) {
                Text(page.title)
                    .font(.appTitle)
                    .accessibilityAddTraits(.isHeader)

                Text(page.message)
                    .font(.appMessage)
            }
            .foregroundStyle(.navyInk)
            .padding(.top, 40)
            .id(viewModel.currentPage)
            .transition(.opacity)

            Spacer()

            Button {
                viewModel.tryBoard()
            } label: {
                Text("Try the board")
                    .font(.appButton)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(.buttonBlack, in: .capsule)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 28)
        .padding(.trailing, isPortrait ? 28 : 0)
        .padding(.top, isPortrait ? 24 : 60)
        .padding(.bottom, 33)
    }

    // MARK: - مؤشر الصفحات
    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(viewModel.pages.indices, id: \.self) { index in
                let isCurrent = index == viewModel.currentPage
                Capsule()
                    .fill(isCurrent ? Color.navyInk : Color.lineGray)
                    .frame(width: isCurrent ? 32 : 8, height: 8)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Page \(viewModel.currentPage + 1) of \(viewModel.pages.count)"))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: viewModel.next()
            case .decrement: viewModel.previous()
            @unknown default: break
            }
        }
    }

    // MARK: - السحب بين الصفحتين
    private var swipe: some Gesture {
        DragGesture(minimumDistance: 30)
            .onEnded { value in
                let swipedLeft = value.translation.width < 0
                let goNext = layoutDirection == .rightToLeft ? !swipedLeft : swipedLeft
                withAnimation(.easeInOut) {
                    if goNext { viewModel.next() } else { viewModel.previous() }
                }
            }
    }
}

// MARK: - الخلفية والصور
private struct OnboardingArt: View {
    let scale: CGFloat
    let isPortrait: Bool
    @Environment(\.layoutDirection) private var layoutDirection

    // مقاس الرسمة قبل التكبير والتصغير
    private var width: CGFloat { isPortrait ? 820 : 563 }
    private var height: CGFloat { isPortrait ? 563 : 820 }

    var body: some View {
        ZStack(alignment: .topLeading) {
            decorations
                // بالإنجليزي تنعكس الرسمة عشان طرف الفرشاة يقابل النص
                .scaleEffect(x: layoutDirection == .rightToLeft ? 1 : -1)

            // برّا الانعكاس، عشان ما تنقلب الكتابة
            Image("Cards")
                .resizable()
                .frame(width: 351, height: 379)
                .overlay { cardContent }
                .offset(x: isPortrait ? 234 : 107, y: isPortrait ? 108 : 314)
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .scaleEffect(scale, anchor: .topLeading)
        .frame(width: width * scale, height: height * scale, alignment: .topLeading)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }

    // MARK: - الصور والكلمات فوق المربعات
    private var cardContent: some View {
        ZStack {
            card("want", image: "CardWant", x: 84, y: 73)
            card("water", image: "CardWater", x: 267, y: 73)
            card("more", image: "CardMore", x: 84, y: 270)
            card("no", image: "CardNo", x: 267, y: 270)
        }
    }

    private func card(_ text: LocalizedStringKey, image: String, x: CGFloat, y: CGFloat) -> some View {
        ZStack {
            // يغطي المربع المنقّط
            Color.white
                .frame(width: 146, height: 120)
                .position(x: x, y: y)

            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: 125, height: 105)
                .position(x: x, y: y)

            Text(text)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.navyInk)
                .position(x: x, y: y + 81)
        }
    }

    // MARK: - الخلفية والهدهد
    private var decorations: some View {
        ZStack(alignment: .topLeading) {
            // بالوضع الواقف ندوّر الفرشاة عشان يصير طرفها تحت
            Image("Bitmap")
                .resizable()
                .frame(width: 563, height: 820)
                .rotationEffect(.degrees(isPortrait ? 90 : 0))
                .frame(width: width, height: height)

            Image("Hoopoe")
                .resizable()
                .frame(width: 204, height: 210)
                .offset(x: isPortrait ? 14 : 10, y: isPortrait ? 40 : 36)

            Image("Bvoice")
                .resizable()
                .frame(width: 138, height: 68)
                .offset(x: isPortrait ? 220 : 213, y: isPortrait ? 34 : 30)

            Image("PinkVoiceArrow")
                .resizable()
                .frame(width: 111, height: 204)
                .rotationEffect(.degrees(90))
                .frame(width: 204, height: 111)
                .offset(x: isPortrait ? 606 : 385, y: isPortrait ? 446 : 708)
        }
        .frame(width: width, height: height, alignment: .topLeading)
    }
}

#Preview("Arabic - Landscape", traits: .landscapeLeft) {
    OnboardingView(viewModel: OnboardingViewModel())
        .environment(\.locale, Locale(identifier: "ar"))
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("Arabic - Portrait", traits: .portrait) {
    OnboardingView(viewModel: OnboardingViewModel())
        .environment(\.locale, Locale(identifier: "ar"))
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("English - Landscape", traits: .landscapeLeft) {
    OnboardingView(viewModel: OnboardingViewModel())
        .environment(\.locale, Locale(identifier: "en"))
        .environment(\.layoutDirection, .leftToRight)
}
