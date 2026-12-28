import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct ParentModeView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ParentModeViewModel
    @State private var sentenceSlots: [BoardWord?] = [nil, nil]
    private let maximumSentenceWords = 6
    @State private var isVoiceEnabled = true

    init(repository: BoardRepository) {
        _viewModel = State(initialValue: ParentModeViewModel(boardRepository: repository))
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                HStack(spacing: AppSpacing.sm) {
                    ParentModeBoard(
                        words: viewModel.words,
                        sentenceSlots: sentenceSlots,
                        isEditing: viewModel.isEditing,
                        availableWidth: max(proxy.size.width - 112, 420),
                        onWordTap: handleWordTap,
                        onDeleteWord: viewModel.showDeleteConfirmation,
                        onClearSentence: clearSentence,
                        onSpeak: speakSentence
                    )

                    ParentModeToolbar(
                        isEditing: viewModel.isEditing,
                        speechLevel: viewModel.speechLevel,
                        isVoiceSelected: viewModel.isShowingVoiceSelection,
                        isSpeechLevelSelected: viewModel.isShowingSpeechLevelSelection,
                        onAddWord: viewModel.showAddWord,
                        onToggleEditing: viewModel.toggleEditingMode,
                        onVoice: viewModel.showVoiceSelection,
                        onSpeechLevel: viewModel.showSpeechLevelSelection,
                        onGuide: { viewModel.isShowingGuide = true },
                        onExit: { dismiss() }
                    )
                }
                .padding(AppSpacing.sm)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(AppColors.mist)

                if viewModel.isShowingVoiceSelection {
                    ParentModeVoiceSelectionOverlay(
                        selectedVoice: viewModel.selectedVoice,
                        onSelect: viewModel.selectVoice,
                        onDismiss: { viewModel.isShowingVoiceSelection = false }
                    )
                }

                if viewModel.isShowingSpeechLevelSelection {
                    ParentModeSpeechLevelSelectionOverlay(
                        selectedLevel: viewModel.speechLevel,
                        onSelect: viewModel.selectSpeechLevel,
                        onDismiss: { viewModel.isShowingSpeechLevelSelection = false }
                    )
                }
            }
        }
        .sheet(isPresented: $viewModel.isShowingAddWord) {
            AddWordView(repository: repository)
        }
        .sheet(isPresented: $viewModel.isShowingEditWord) {
            if let word = viewModel.selectedWord {
                EditWordView(repository: repository, word: word)
            }
        }
#if os(iOS)
        .fullScreenCover(isPresented: $viewModel.isShowingGuide) {
            ParentModeGuideView {
                viewModel.isShowingGuide = false
            }
        }
#else
        .sheet(isPresented: $viewModel.isShowingGuide) {
            ParentModeGuideView {
                viewModel.isShowingGuide = false
            }
        }
#endif
        .sheet(isPresented: $viewModel.isShowingDeleteConfirmation) {
            if let word = viewModel.selectedWord {
                DeleteConfirmationView(
                    word: word,
                    onDelete: viewModel.deleteSelectedWord,
                    onReset: viewModel.resetSelectedWord,
                    onCancel: {
                        viewModel.isShowingDeleteConfirmation = false
                        viewModel.selectedWord = nil
                    }
                )
                .presentationDetents([.medium])
            }
        }
    }

    private var repository: BoardRepository {
        viewModel.repositoryForPresentation
    }

    private func handleWordTap(_ word: BoardWord) {
        if viewModel.isEditing {
            viewModel.showEditWord(word)
            return
        }

        if let emptySlot = sentenceSlots.firstIndex(where: { $0 == nil }) {
            sentenceSlots[emptySlot] = word
        } else if sentenceSlots.count < maximumSentenceWords {
            sentenceSlots.append(word)
        }
    }

    private func clearSentence() {
        sentenceSlots = [nil, nil]
    }

    private func speakSentence() {
        guard isVoiceEnabled else { return }
        // AudioPlayer is currently a project stub; the sentence control remains
        // ready for the shared audio service when its playback API is available.
    }
}

private struct ParentModeBoard: View {
    let words: [BoardWord]
    let sentenceSlots: [BoardWord?]
    let isEditing: Bool
    let availableWidth: CGFloat
    let onWordTap: (BoardWord) -> Void
    let onDeleteWord: (BoardWord) -> Void
    let onClearSentence: () -> Void
    let onSpeak: () -> Void

    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            ParentModeSentenceBar(
                sentenceSlots: sentenceSlots,
                onClear: onClearSentence,
                onSpeak: onSpeak
            )

            ParentModeBoardHeader(isEditing: isEditing)

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.xs), count: 6),
                spacing: AppSpacing.xs
            ) {
                ForEach(words) { word in
                    ParentModeWordTile(
                        word: word,
                        isEditing: isEditing,
                        onTap: { onWordTap(word) },
                        onDelete: { onDeleteWord(word) }
                    )
                }
            }
            .frame(maxWidth: availableWidth)
            .frame(maxHeight: .infinity, alignment: .top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

private struct ParentModeBoardHeader: View {
    let isEditing: Bool

    var body: some View {
        HStack {
            Text(isEditing ? String(localized: "Tap a word to edit it") : String(localized: "Communication board"))
                .font(AppTypography.headline)
                .foregroundStyle(AppColors.secondaryText)
            Spacer()
        }
        .frame(height: 32)
    }
}

private struct ParentModeSentenceBar: View {
    let sentenceSlots: [BoardWord?]
    let onClear: () -> Void
    let onSpeak: () -> Void

    var body: some View {
        HStack(spacing: AppSpacing.xs) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppSpacing.xs) {
                    ForEach(Array(sentenceSlots.enumerated()), id: \.offset) { _, word in
                        SentenceSlot(word: word)
                    }
                }
                .padding(.horizontal, AppSpacing.sm)
            }
            .frame(maxWidth: .infinity, maxHeight: 52)
            .background(AppColors.white)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.large))
            .overlay {
                RoundedRectangle(cornerRadius: AppRadius.large)
                    .stroke(AppColors.line, lineWidth: 1)
            }

            Button(action: onSpeak) {
                Label(String(localized: "Sentence"), systemImage: "speaker.wave.2.fill")
                    .font(AppTypography.callout)
                    .foregroundStyle(AppColors.white)
                    .padding(.horizontal, AppSpacing.md)
                    .frame(height: 52)
                    .background(AppColors.warmOrange)
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.large))
            }
            .buttonStyle(.plain)

            Button(action: onClear) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(AppColors.buttonBlack)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(String(localized: "Clear sentence"))
        }
        .frame(maxWidth: .infinity)
    }
}

private struct SentenceSlot: View {
    let word: BoardWord?

    var body: some View {
        Group {
            if let word {
                Text(word.arabicText)
                    .font(AppTypography.headline)
                    .foregroundStyle(AppColors.navyInk)
            } else {
                RoundedRectangle(cornerRadius: AppRadius.small)
                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [4]))
                    .foregroundStyle(AppColors.calmBlue)
                    .frame(width: 72, height: 36)
            }
        }
        .frame(minWidth: 72, minHeight: 36)
    }
}

private struct ParentModeWordTile: View {
    let word: BoardWord
    let isEditing: Bool
    let onTap: () -> Void
    let onDelete: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Button(action: onTap) {
                VStack(spacing: AppSpacing.xs) {
                Group {
#if canImport(UIKit)
                    if let picture = word.picture, let image = UIImage(data: picture) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    } else {
                        symbolPlaceholder
                    }
#elseif canImport(AppKit)
                    if let picture = word.picture, let image = NSImage(data: picture) {
                        Image(nsImage: image)
                            .resizable()
                            .scaledToFill()
                    } else {
                        symbolPlaceholder
                    }
#endif
                }
                .frame(maxWidth: .infinity)
                .frame(height: 68)
                .background(AppColors.mist)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.small))
                .overlay {
                    RoundedRectangle(cornerRadius: AppRadius.small)
                        .stroke(AppColors.calmBlue.opacity(0.7), style: StrokeStyle(lineWidth: 1, dash: [3]))
                }

                Text(word.arabicText)
                    .font(AppTypography.tile)
                    .foregroundStyle(AppColors.navyInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .frame(maxWidth: .infinity)
            }
            .padding(AppSpacing.xs)
            .frame(minHeight: 112)
            .background(AppColors.white)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.large))
            .overlay {
                RoundedRectangle(cornerRadius: AppRadius.large)
                    .stroke(isEditing ? AppColors.warmOrange : AppColors.line, lineWidth: isEditing ? 2 : 1)
            }
            }
            .buttonStyle(.plain)

            if isEditing && (word.isAdded || word.hasChangedText) {
                Button(action: onDelete) {
                    Image(systemName: word.isAdded ? "trash.fill" : "arrow.counterclockwise")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(word.isAdded ? .red : AppColors.warmOrange)
                        .frame(width: 32, height: 32)
                        .background(AppColors.white.opacity(0.94))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .padding(AppSpacing.xs)
                .accessibilityLabel(word.isAdded ? String(localized: "Delete word") : String(localized: "Reset word"))
            }
        }
    }

    private var symbolPlaceholder: some View {
        Image(systemName: "photo")
            .font(.system(size: 22))
            .foregroundStyle(AppColors.secondaryText)
    }
}

#Preview {
    ParentModeView(repository: BoardRepository())
}
