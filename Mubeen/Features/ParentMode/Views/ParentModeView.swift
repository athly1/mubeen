import SwiftUI
import TipKit
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct ParentModeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AudioPlayer.self) private var audioPlayer
    @AppStorage("childVoice") private var childVoice: ChildVoice = .boy
    @State private var viewModel: ParentModeViewModel
    private let modelingCoordinator: ModelingCoordinator
    private let scenarios: [ModelingScenario]
    @State private var sentenceSlots: [BoardWord?] = [nil, nil]
    @State private var selectedCategory: WordCategory?
    @State private var isVoiceEnabled = true

    // النصائح بالترتيب: كلمة جديدة، ثم تعديل، ثم اختيار كلمة، ثم دليل التواصل
    @State private var tips = TipGroup(.ordered) {
        AddWordTip()
        EditWordTip()
        PickWordTip()
        GuideTip()
    }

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
                        character: childVoice,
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
                        onAddWord: {
                            finish(AddWordTip())
                            viewModel.showAddWord()
                        },
                        onToggleEditing: {
                            // إذا ضغط "تم" بدون ما يختار كلمة، ننتقل للي بعدها
                            if viewModel.isEditing { finish(PickWordTip()) } else { finish(EditWordTip()) }
                            viewModel.toggleEditingMode()
                        },
                        onVoice: viewModel.showVoiceSelection,
                        onSpeechLevel: viewModel.showSpeechLevelSelection,
                        onGuide: {
                            finish(GuideTip())
                            viewModel.isShowingGuide = true
                        },
                        onExit: { dismiss() }
                    )
                }
                .padding(AppSpacing.sm)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(AppColors.mist)
                .overlayPreferenceValue(TipSpotKey.self) { spots in
                    GeometryReader { proxy in
                        tipLayer(spots, proxy)
                    }
                    .environment(\.layoutDirection, .leftToRight)
                }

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
        // إذا سكر نصيحة التعديل بـ ✕، ما نوقف عند "اختر كلمة"
        .onChange(of: tips.currentTip is PickWordTip) { _, isPicking in
            if isPicking && !viewModel.isEditing { finish(PickWordTip()) }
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

    // MARK: - النصائح

    /// ينهي النصيحة إذا كان دورها الحين، فتطلع اللي بعدها.
    private func finish<T: Tip>(_ tip: T) {
        if tips.currentTip is T { tip.invalidate(reason: .actionPerformed) }
    }

    @ViewBuilder
    private func tipLayer(_ spots: [TipSpot: Anchor<CGRect>], _ proxy: GeometryProxy) -> some View {
        if let tip = tips.currentTip as? AddWordTip, let spot = spots[.addWord] {
            TipBubble(tip: tip, spot: .addWord, target: proxy[spot], size: proxy.size, isBeside: true)
        } else if let tip = tips.currentTip as? EditWordTip, let spot = spots[.editWord] {
            TipBubble(tip: tip, spot: .editWord, target: proxy[spot], size: proxy.size, isBeside: true)
        } else if viewModel.isEditing, let tip = tips.currentTip as? PickWordTip, let spot = spots[.word] {
            TipBubble(tip: tip, spot: .word, target: proxy[spot], size: proxy.size)
        } else if let tip = tips.currentTip as? GuideTip, let spot = spots[.guide] {
            TipBubble(tip: tip, spot: .guide, target: proxy[spot], size: proxy.size, isBeside: true)
        }
    }

    private var repository: BoardRepository {
        viewModel.repositoryForPresentation
    }

    private var parentVoice: ParentVoice {
        childVoice == .girl ? .girl : .boy
    }

    private func selectVoice(_ voice: ParentVoice) {
        viewModel.selectVoice(voice)
        childVoice = voice.childVoice
    }

    private func handleWordTap(_ word: BoardWord) {
        if viewModel.isEditing {
            finish(PickWordTip())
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
    let character: ChildVoice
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
                    // نصيحة "اختر كلمة" على أول كلمة
                    .tipSpot(.word, isOn: word.id == words.first?.id)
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
    let character: ChildVoice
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
    let character: ChildVoice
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
                        Image(character == .girl ? "BoardGirl" : "BoardBoy")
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
                        Image(character == .girl ? "BoardGirl" : "BoardBoy")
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

            if isEditing && (word.isAdded || word.hasChanges) {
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
        "word_ball": .boardFootball,
        "word_pen": .boardPencil,
        "word_chair": .boardChair,
        "word_home": .boardHouse,
        "word_school": .boardSchool,
        "word_bathroom": .boardToilet,
        "word_car": .boardCar,
        "word_water": .boardWater,
        "word_milk": .boardMilk,
        "word_juice": .boardOrangeJuice,
        "word_bread": .boardBread,
        "word_rice": .boardRice,
        "word_chicken": .boardChickenLeg,
        "word_apple": .boardApple,
        "word_banana": .boardBanana,
        "word_dates": .boardDates,
        "word_eggs": .boardEggs,
        "word_cheese": .boardCheese,
        "word_yogurt": .boardYogurt,
        "word_phone": .boardMobilePhone,
        "word_bag": .boardSchoolBag,
        "word_food": .boardFood
    ]

    static func image(for word: BoardWord, character: ChildVoice) -> ImageResource? {
        character.illustration(for: word.id)
            ?? FamilyPictures.images[word.id]
            ?? foodAndObjectImages[word.id]
            ?? BoardPictures.images[word.id]
    }

    static func categoryImage(for category: WordCategory, character: ChildVoice) -> ImageResource? {
        switch category {
        case .core:
            return nil
        case .people:
            return BoardPictures.images["word_mom"]
        case .feelings:
            return character.illustration(for: "word_excited")
        case .actions:
            return character.illustration(for: "word_go")
        case .places:
            return foodAndObjectImages["word_home"]
        case .things:
            return foodAndObjectImages["word_ball"]
        case .food:
            return foodAndObjectImages["word_apple"]
        }
    }
}

#Preview {
    ParentModeView(
        repository: .preview(),
        modelingCoordinator: ModelingCoordinator(),
        scenarios: ModelingScenarioRepository().scenarios
    )
    .environment(AudioPlayer())
}
