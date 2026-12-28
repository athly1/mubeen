import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct ParentModeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AudioPlayer.self) private var audioPlayer
    @AppStorage("boardCharacter") private var boardCharacter: BoardCharacter = .boy
    @State private var viewModel: ParentModeViewModel
    private let modelingCoordinator: ModelingCoordinator
    private let scenarios: [ModelingScenario]
    @State private var sentenceSlots: [BoardWord?] = [nil, nil]
    @State private var selectedCategory: WordCategory?
    @State private var isVoiceEnabled = true

    init(
        repository: BoardRepository,
        modelingCoordinator: ModelingCoordinator,
        scenarios: [ModelingScenario]
    ) {
        _viewModel = State(initialValue: ParentModeViewModel(boardRepository: repository))
        self.modelingCoordinator = modelingCoordinator
        self.scenarios = scenarios
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                HStack(spacing: AppSpacing.sm) {
                    ParentModeBoard(
                        words: selectedCategory.map(viewModel.words(in:)) ?? viewModel.words,
                        categories: viewModel.categories,
                        selectedCategory: selectedCategory,
                        character: boardCharacter,
                        sentenceSlots: sentenceSlots,
                        isEditing: viewModel.isEditing,
                        availableWidth: max(proxy.size.width - 112, 420),
                        onWordTap: handleWordTap,
                        onCategoryTap: { category in
                            selectedCategory = selectedCategory == category ? nil : category
                        },
                        onClearCategory: { selectedCategory = nil },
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
                        selectedVoice: viewModel.selectedVoice ?? parentVoice,
                        onSelect: selectVoice,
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
            ParentModeGuideView(
                scenarios: scenarios,
                onClose: { viewModel.isShowingGuide = false },
                onStartModeling: startModeling
            )
        }
#else
        .sheet(isPresented: $viewModel.isShowingGuide) {
            ParentModeGuideView(
                scenarios: scenarios,
                onClose: { viewModel.isShowingGuide = false },
                onStartModeling: startModeling
            )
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

    private var parentVoice: ParentVoice {
        boardCharacter == .girl ? .girl : .boy
    }

    private func selectVoice(_ voice: ParentVoice) {
        viewModel.selectVoice(voice)
        boardCharacter = voice.boardCharacter
    }

    private func handleWordTap(_ word: BoardWord) {
        if viewModel.isEditing {
            viewModel.showEditWord(word)
            return
        }

        if let emptySlot = sentenceSlots.firstIndex(where: { $0 == nil }) {
            sentenceSlots[emptySlot] = word
        } else {
            sentenceSlots.append(word)
        }
    }

    private func clearSentence() {
        sentenceSlots = [nil, nil]
    }

    private func speakSentence() {
        guard isVoiceEnabled else { return }
        let words = sentenceSlots.compactMap { $0 }
        audioPlayer.play(words, voice: parentVoice.childVoice)
    }

    private func startModeling(_ scenario: ModelingScenario) {
        modelingCoordinator.start(scenario)
        viewModel.isShowingGuide = false
        dismiss()
    }
}

private struct ParentModeBoard: View {
    let words: [BoardWord]
    let categories: [WordCategory]
    let selectedCategory: WordCategory?
    let character: BoardCharacter
    let sentenceSlots: [BoardWord?]
    let isEditing: Bool
    let availableWidth: CGFloat
    let onWordTap: (BoardWord) -> Void
    let onCategoryTap: (WordCategory) -> Void
    let onClearCategory: () -> Void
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

            ParentModeBoardHeader(
                isEditing: isEditing,
                selectedCategory: selectedCategory,
                onClearCategory: onClearCategory
            )

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.xs), count: 6),
                spacing: AppSpacing.xs
            ) {
                ForEach(words) { word in
                    ParentModeWordTile(
                        word: word,
                        character: character,
                        isEditing: isEditing,
                        onTap: { onWordTap(word) },
                        onDelete: { onDeleteWord(word) }
                    )
                }

                ForEach(categories) { category in
                    ParentModeCategoryTile(
                        category: category,
                        character: character,
                        isSelected: selectedCategory == category,
                        onTap: { onCategoryTap(category) }
                    )
                }
            }
            .frame(maxWidth: availableWidth)
            .frame(maxHeight: .infinity, alignment: .top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

private struct ParentModeCategoryTile: View {
    let category: WordCategory
    let character: BoardCharacter
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: AppSpacing.xs) {
                if let image = ParentModeAssetCatalog.categoryImage(for: category, character: character) {
                    Image(image)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 68)
                        .accessibilityHidden(true)
                } else {
                    Image(systemName: category.systemImage)
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(AppColors.blueText)
                        .frame(height: 68)
                }

                Text(category.localizedTitle)
                    .font(AppTypography.tile)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
            }
            .foregroundStyle(AppColors.navyInk)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 112)
            .padding(AppSpacing.xs)
            .background(AppColors.white)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.large))
            .overlay {
                RoundedRectangle(cornerRadius: AppRadius.large)
                    .stroke(isSelected ? AppColors.warmOrange : AppColors.line, lineWidth: isSelected ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(category.localizedTitle)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct ParentModeBoardHeader: View {
    let isEditing: Bool
    let selectedCategory: WordCategory?
    let onClearCategory: () -> Void

    var body: some View {
        HStack {
            Text(headerTitle)
                .font(AppTypography.headline)
                .foregroundStyle(AppColors.secondaryText)
            Spacer()

            if selectedCategory != nil {
                Button(action: onClearCategory) {
                    Label(String(localized: "Communication board"), systemImage: "house.fill")
                        .font(AppTypography.callout)
                        .foregroundStyle(AppColors.blueText)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(String(localized: "Communication board"))
            }
        }
        .frame(height: 32)
    }

    private var headerTitle: String {
        if isEditing {
            return String(localized: "Tap a word to edit it")
        }
        if let selectedCategory {
            return selectedCategory.localizedTitle
        }
        return String(localized: "Communication board")
    }
}

private struct ParentModeSentenceBar: View {
    let sentenceSlots: [BoardWord?]
    let onClear: () -> Void
    let onSpeak: () -> Void

    var body: some View {
        HStack(spacing: AppSpacing.xs) {
            ScrollViewReader { reader in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppSpacing.xs) {
                        ForEach(Array(sentenceSlots.enumerated()), id: \.offset) { index, word in
                            SentenceSlot(word: word)
                                .id(index)
                        }
                    }
                    .padding(.horizontal, AppSpacing.sm)
                }
                .onChange(of: sentenceSlots.count) { _, count in
                    guard count > 0 else { return }
                    withAnimation(.easeOut(duration: 0.2)) {
                        reader.scrollTo(count - 1, anchor: .trailing)
                    }
                }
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
    let character: BoardCharacter
    let isEditing: Bool
    let onTap: () -> Void
    let onDelete: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Button(action: onTap) {
                VStack(spacing: AppSpacing.xs) {
                Group {
#if canImport(UIKit)
                    if word.id == "word_i" {
                        Image(character.rawValue)
                            .resizable()
                            .scaledToFit()
                    } else if let picture = word.picture, let image = UIImage(data: picture) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    } else if let resource = ParentModeAssetCatalog.image(for: word, character: character) {
                        Image(resource)
                            .resizable()
                            .scaledToFit()
                    } else {
                        symbolPlaceholder
                    }
#elseif canImport(AppKit)
                    if word.id == "word_i" {
                        Image(character.rawValue)
                            .resizable()
                            .scaledToFit()
                    } else if let picture = word.picture, let image = NSImage(data: picture) {
                        Image(nsImage: image)
                            .resizable()
                            .scaledToFill()
                    } else if let resource = ParentModeAssetCatalog.image(for: word, character: character) {
                        Image(resource)
                            .resizable()
                            .scaledToFit()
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

private enum ParentModeAssetCatalog {
    private static let foodAndObjectImages: [String: ImageResource] = [
        "كورة": .boardFootball,
        "قلم": .boardPencil,
        "كرسي": .boardChair,
        "البيت": .boardHouse,
        "المدرسة": .boardSchool,
        "الحمام": .boardToilet,
        "السيارة": .boardCar,
        "موية": .boardWater,
        "حليب": .boardMilk,
        "عصير": .boardOrangeJuice,
        "خبز": .boardBread,
        "رز": .boardRice,
        "دجاج": .boardChickenLeg,
        "تفاح": .boardApple,
        "موز": .boardBanana,
        "تمر": .boardDates,
        "بيض": .boardEggs,
        "جبن": .boardCheese,
        "زبادي": .boardYogurt,
        "جوال": .boardMobilePhone,
        "شنطة": .boardSchoolBag,
        "أكل": .boardFood
    ]

    static func image(for word: BoardWord, character: BoardCharacter) -> ImageResource? {
        character.illustration(for: word.arabicText)
            ?? FamilyPictures.images[word.arabicText]
            ?? foodAndObjectImages[word.arabicText]
            ?? BoardPictures.images[word.arabicText]
    }

    static func categoryImage(for category: WordCategory, character: BoardCharacter) -> ImageResource? {
        switch category {
        case .people:
            return BoardPictures.images["ماما"]
        case .feelings:
            return character.illustration(for: "متحمس")
        case .actions:
            return character.illustration(for: "أروح")
        case .places:
            return foodAndObjectImages["البيت"]
        case .things:
            return foodAndObjectImages["كورة"]
        case .food:
            return foodAndObjectImages["تفاح"]
        }
    }
}

#Preview {
    ParentModeView(
        repository: BoardRepository(),
        modelingCoordinator: ModelingCoordinator(),
        scenarios: ModelingScenarioRepository().scenarios
    )
}
