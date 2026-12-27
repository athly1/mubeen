import SwiftUI

struct VoiceSelectionView: View {
    // فاضي = ما اختار للحين، فيطلع الكارد. Saved, so the card shows only once.
    @AppStorage("childVoice") private var selectedVoice: ChildVoice?

    var body: some View {
        ZStack {
            ContentView()

            if selectedVoice == nil {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                VoiceCard { voice in
                    selectedVoice = voice
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut, value: selectedVoice)
    }
}

// MARK: - كارد الاختيار
private struct VoiceCard: View {
    let onChoose: (ChildVoice) -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Who is the board for?")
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
                }
            }
        }
        .foregroundStyle(.navyInk)
        .padding(28)
        .background(.white, in: RoundedRectangle(cornerRadius: 28))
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

#Preview("English", traits: .landscapeLeft) {
    VoiceSelectionView()
        .environment(AudioPlayer())
        .environment(BoardRepository.preview())
        .environment(\.locale, Locale(identifier: "en"))
}
