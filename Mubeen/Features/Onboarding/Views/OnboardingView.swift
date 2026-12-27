import SwiftUI

struct OnboardingView: View {
    let viewModel: OnboardingViewModel
    @Environment(\.layoutDirection) private var layoutDirection

    var body: some View {
        GeometryReader { geo in
            HStack(spacing: 60) {
                textColumn
                OnboardingArt(scale: geo.size.height / 820)
            }
        }
        .background(Color(red: 254/255, green: 253/255, blue: 254/255))
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .gesture(swipe)
    }

    // MARK: - النصوص والزر
    private var textColumn: some View {
        let page = viewModel.pages[viewModel.currentPage]

        return VStack(alignment: .leading, spacing: 0) {
            pageIndicator

            VStack(alignment: .leading, spacing: 32) {
                Text(page.title)
                    .font(.appTitle)
                    .accessibilityAddTraits(.isHeader)

                Text(page.message)
                    .font(.appSubtitle)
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
        .padding(.top, 60)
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
    @Environment(\.layoutDirection) private var layoutDirection

    var body: some View {
        ZStack(alignment: .topLeading) {
            decorations
                // بالإنجليزي تنعكس الرسمة عشان طرف الفرشاة يقابل النص
                .scaleEffect(x: layoutDirection == .rightToLeft ? 1 : -1)

            // برّا الانعكاس، عشان ما تنقلب الكتابة
            Image("Cards")
                .resizable()
                .frame(width: 351, height: 379)
                .overlay { cardWords }      // جديد
                .offset(x: 107, y: 314)
        }
        .frame(width: 563, height: 820, alignment: .topLeading)
        .scaleEffect(scale, anchor: .topLeading)
        .frame(width: 563 * scale, height: 820 * scale, alignment: .topLeading)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }

    // جديد: الكلمات فوق المربعات
    private var cardWords: some View {
        ZStack {
            word("want", x: 84, y: 154)
            word("water", x: 267, y: 154)
            word("more", x: 84, y: 352)
            word("no", x: 267, y: 352)
        }
    }

    private func word(_ text: LocalizedStringKey, x: CGFloat, y: CGFloat) -> some View {
        Text(text)
            .font(.system(size: 22, weight: .semibold))
            .foregroundStyle(.navyInk)
            .position(x: x, y: y)
    }

    private var decorations: some View {
        ZStack(alignment: .topLeading) {
            Image("Bitmap")
                .resizable()
                .frame(width: 563, height: 820)

            Image("Hoopoe")
                .resizable()
                .frame(width: 204, height: 210)
                .offset(x: 10, y: 36)

            Image("Bvoice")
                .resizable()
                .frame(width: 138, height: 68)
                .offset(x: 213, y: 30)

            Image("PinkVoiceArrow")
                .resizable()
                .frame(width: 111, height: 204)
                .rotationEffect(.degrees(90))
                .frame(width: 204, height: 111)
                .offset(x: 385, y: 708)
        }
        .frame(width: 563, height: 820, alignment: .topLeading)
    }
}

#Preview("Arabic", traits: .landscapeLeft) {
    OnboardingView(viewModel: OnboardingViewModel())
        .environment(\.locale, Locale(identifier: "ar"))
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("English", traits: .landscapeLeft) {
    OnboardingView(viewModel: OnboardingViewModel())
        .environment(\.locale, Locale(identifier: "en"))
        .environment(\.layoutDirection, .leftToRight)
}
