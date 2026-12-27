import SwiftUI

struct VoiceSelectionView: View {
    @State private var viewModel = VoiceSelectionViewModel()

    var body: some View {
        ZStack {
            // مؤقت: بدّليه بصفحة اللوحة لما تجهز
            Color.mist
                .ignoresSafeArea()
            Text("Board")
                .font(.appTitle)
                .foregroundStyle(.navyInk)

            if viewModel.selectedVoice == nil {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                VoiceCard { voice in
                    viewModel.choose(voice)
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut, value: viewModel.selectedVoice)
    }
}

// MARK: - كارد الاختيار
private struct VoiceCard: View {
    let onChoose: (VoiceChoice) -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Who is the board for?")
                .font(.appTitle)
                .accessibilityAddTraits(.isHeader)

            HStack(spacing: 20) {
                ForEach(VoiceChoice.allCases) { voice in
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

    private func option(_ voice: VoiceChoice) -> some View {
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
        .environment(\.locale, Locale(identifier: "ar"))
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("English", traits: .landscapeLeft) {
    VoiceSelectionView()
        .environment(\.locale, Locale(identifier: "en"))
}
