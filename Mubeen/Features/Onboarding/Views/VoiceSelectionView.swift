import SwiftUI

struct VoiceSelectionView: View {
    // فاضي = ما اختار للحين، فيطلع الكارد. Saved, so the card shows only once.
    @AppStorage("childVoice") private var selectedVoice: ChildVoice?
    // فاضي = ما اختار للحين. true = يبغى الجولة، false = تخطاها.
    @AppStorage("showsTips") private var showsTips: Bool?

    private var isShowingCard: Bool { selectedVoice == nil || showsTips == nil }

    var body: some View {
        ZStack {
            ContentView()
                // VoiceOver stays on the card until the choices are made.
                .accessibilityHidden(isShowingCard)

            if isShowingCard {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
            }

            if selectedVoice == nil {
                VoiceCard { voice in
                    selectedVoice = voice
                }
                .transition(.opacity)
            } else if showsTips == nil {
                // A hidden voice card sets the size, so both cards match exactly.
                VoiceCard { _ in }
                    .hidden()
                    .accessibilityHidden(true)
                    .overlay {
                        TourCard { showsTips = $0 }
                    }
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut, value: selectedVoice)
        .animation(.easeInOut, value: showsTips)
    }
}

// MARK: - كارد الجولة
private struct TourCard: View {
    let onChoose: (Bool) -> Void

    var body: some View {
        VStack(spacing: 14) {
            Image("Hoopoe")
                .resizable()
                .scaledToFit()
                .frame(height: 90)
                .accessibilityHidden(true)

            Text("Quick tour?")
                .font(.appTitle)
                .accessibilityAddTraits(.isHeader)

            Text("Learn the board step by step.")
                .font(.appMessage)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            Button {
                onChoose(true)
            } label: {
                Text("Start the tour")
                    .font(.appButton)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(.buttonBlack, in: .capsule)
            }
            .buttonStyle(.plain)

            Button {
                onChoose(false)
            } label: {
                Text("Skip")
                    .font(.appButton)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, -6)
        }
        .foregroundStyle(.navyInk)
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.white, in: RoundedRectangle(cornerRadius: 28))
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }
}

// MARK: - كارد الاختيار
private struct VoiceCard: View {
    let onChoose: (ChildVoice) -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Voice preference")
                .font(.appTitle)
                .accessibilityAddTraits(.isHeader)

            HStack(spacing: 20) {
                ForEach(ChildVoice.allCases, id: \.self) { voice in
                    Button {
                        onChoose(voice)
                    } label: {
                        option(voice)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(voice.title)
                }
            }
        }
        .foregroundStyle(.navyInk)
        .padding(28)
        .background(.white, in: RoundedRectangle(cornerRadius: 28))
        // One container carries the modal trait. On the bare VStack, each child became its own
        // modal element and VoiceOver only kept the last one, so the first button (girl) was unreachable.
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }

    private func option(_ voice: ChildVoice) -> some View {
        VStack(spacing: 14) {
            // تغيّر: الصورة بدل المربع المنقّط
            Image(voice == .girl ? "VoiceGirl" : "VoiceBoy")
                .resizable()
                .scaledToFit()
                .frame(width: 180, height: 220)
                .accessibilityHidden(true)

            Text(voice.title)
                .font(.appSubtitle)
        }
        .padding(14)
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .strokeBorder(Color.lineGray, lineWidth: 1.5)
        }
        .contentShape(Rectangle())
    }
}

#Preview("Arabic", traits: .landscapeLeft) {
    VoiceSelectionView()
        .environment(AudioPlayer())
        .environment(BoardRepository.preview())
        .environment(\.locale, Locale(identifier: "ar"))
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("Tour card - Arabic", traits: .landscapeLeft) {
    VoiceCard { _ in }
        .hidden()
        .overlay { TourCard { _ in } }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.gray)
        .environment(\.locale, Locale(identifier: "ar"))
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("English", traits: .landscapeLeft) {
    VoiceSelectionView()
        .environment(AudioPlayer())
        .environment(BoardRepository.preview())
        .environment(\.locale, Locale(identifier: "en"))
}
