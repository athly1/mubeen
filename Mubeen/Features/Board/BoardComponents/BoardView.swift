import SwiftUI
import TipKit

struct BoardView: View {
    var voice: ChildVoice
    @Environment(AudioPlayer.self) private var audio
    // The words, from words.json plus the caregiver's changes. Never copied here.
    @Environment(BoardRepository.self) private var repository
    // The practice scenario started from the communication guide. Optional, so previews work without it.
    @Environment(ModelingCoordinator.self) private var modeling: ModelingCoordinator?
    @Environment(\.locale) private var locale
    @State private var sentence: [BoardWord] = []
    @State private var folder: WordCategory?
    // Parent Mode runs on this same board; nil means the child's normal board.
    @State private var parentMode: ParentModeViewModel?

    // التسلسل: أبغى، ثم موية، ثم تكلم، ثم المجلد، ثم البيت، ثم وضع الوالدين
    @State private var tips = TipGroup(.ordered) {
        TapWordTip()
        SecondWordTip()
        SpeakTip()
        FoldersTip()
        HomeTip()
        ParentModeTip()
    }
    // نصائح وضع الوالدين: كلمة جديدة، ثم تعديل، ثم اختيار كلمة، ثم دليل التواصل
    @State private var parentTips = TipGroup(.ordered) {
        AddWordTip()
        EditWordTip()
        PickWordTip()
        GuideTip()
    }
    // فاضي = كارد اختيار الصوت لسه ظاهر
    @AppStorage("childVoice") private var chosenVoice: ChildVoice?

    // ما تطلع أي نصيحة إلا بعد اختيار الصوت
    private var currentTip: (any Tip)? {
        chosenVoice == nil ? nil : parentMode == nil ? tips.currentTip : parentTips.currentTip
    }

    // cover: the word whose picture shows on the folder.
    private static let folderStyles: [WordCategory: (title: String, color: Color, cover: String)] = [
        .people: ("الأشخاص", .pink, "word_mom"),
        .feelings: ("المشاعر", .purple, "word_excited"),
        .actions: ("الأفعال", .indigo, "word_go"),
        .places: ("الأماكن", .purple.opacity(0.7), "word_home"),
        .things: ("الأشياء", .blue, "word_ball"),
        .food: ("الأكل", .orange, "word_apple")
    ]

    var body: some View {
        HStack(spacing: 0) {
            // First in right-to-left, so the sidebar sits on the right of the board.
            if let parentMode {
                ParentModeView(viewModel: parentMode, finishTip: finish, onExit: { self.parentMode = nil })
                    .padding(.trailing, 14)
            }
            board
        }
        // وقت النصيحة تتظلل الشاشة، وينضغط الزر المضاء بس أو "التالي"
        .overlayPreferenceValue(TipSpotKey.self) { spots in
            GeometryReader { proxy in
                tipLayer(spots, proxy)
            }
            .environment(\.layoutDirection, .leftToRight)
            .animation(.easeInOut(duration: 0.25), value: currentSpot)
        }
        .background(Color(white: 0.98))
        .environment(\.layoutDirection, .rightToLeft)
        .overlay {
            if let parentMode { ParentModeChoiceOverlays(viewModel: parentMode) }
        }
        // إذا سكر نصيحة التعديل بـ ✕، ما نوقف عند "اختر كلمة"
        .onChange(of: parentTips.currentTip is PickWordTip) { _, isPicking in
            if isPicking, parentMode?.isEditing != true { finish(PickWordTip()) }
        }
    }

    private var board: some View {
        GeometryReader { geo in
            let columns = geo.size.width >= 700 ? 6 : 3
            let gap: CGFloat = columns == 6 ? 14 : 8
            let height = max(100, (geo.size.height - 86 - gap * 5) / CGFloat(24 / columns))
            VStack(spacing: gap) {
                toolbar
                if let scenario = modeling?.activeScenario {
                    ModelingInstructionOverlay(
                        scenario: scenario,
                        categoryGuidance: folderGuidance,
                        onFinish: { modeling?.finish() }
                    )
                }
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: gap), count: columns), spacing: gap) {
                        let words = folder.map(repository.words(in:)) ?? repository.mainBoardWords
                        // At least 18 cells keep the folders in place; a folder with added words grows and scrolls.
                        ForEach(0..<max(18, words.count), id: \.self) { index in
                            if index < words.count {
                                card(words[index], height: height)
                            } else if columns == 6 {
                                Color.clear.frame(height: height)
                            }
                        }
                        ForEach(WordCategory.folders) { category in
                            folderButton(category, height: height)
                        }
                    }.padding(5)
                }
            }.padding(gap)
        }
        .foregroundStyle(Color(white: 0.12))
        .buttonStyle(.plain)
    }

    // MARK: - النصائح

    /// جديد: ينهي النصيحة إذا كان دورها الحين، فتطلع اللي بعدها.
    private func finish(_ tip: any Tip) {
        if let current = currentTip, type(of: current) == type(of: tip) { tip.invalidate(reason: .actionPerformed) }
    }

    /// زر "التالي": يكمل الجولة بدون ما يضغط المستخدم الزر المضاء.
    private func goNext(from tip: any Tip) {
        switch tip {
        case is TapWordTip:
            addToSentence("word_want") // نضيف الكلمة، عشان تكون فيه جملة لما يوصل "تكلم"
        case is SecondWordTip:
            addToSentence("word_water")
        case is FoldersTip:
            folder = WordCategory.folders.first // نفتح المجلد، عشان يطلع زر البيت للنصيحة اللي بعدها
        case is HomeTip:
            folder = nil
        case is PickWordTip:
            if parentMode?.isEditing == true { parentMode?.toggleEditingMode() }
        default:
            break
        }
        finish(tip)
    }

    private func addToSentence(_ id: String) {
        guard let word = repository.mainBoardWords.first(where: { $0.id == id }) else { return }
        sentence.append(word)
    }

    /// مكان النصيحة الحالية.
    private var currentSpot: TipSpot? {
        switch currentTip {
        case is TapWordTip: return .word
        case is SecondWordTip: return .secondWord
        case is SpeakTip: return .speak
        case is FoldersTip: return .folder
        case is HomeTip: return .home
        case is ParentModeTip: return .parentMode
        case is AddWordTip: return .addWord
        case is EditWordTip: return .editWord
        case is PickWordTip: return parentMode?.isEditing == true ? .word : nil
        case is GuideTip: return .guide
        default: return nil
        }
    }

    /// يظلل الشاشة ويحط النصيحة عند زرها.
    @ViewBuilder
    private func tipLayer(_ spots: [TipSpot: Anchor<CGRect>], _ proxy: GeometryProxy) -> some View {
        if let tip = currentTip, let spot = currentSpot, let anchor = spots[spot] {
            let target = proxy[anchor]
            // إذا الزر مو ظاهر على الشاشة ما نظلل، عشان ما يعلق المستخدم
            if CGRect(origin: .zero, size: proxy.size).contains(CGPoint(x: target.midX, y: target.midY)) {
                TipSpotlight(target: target)
                TipBubble(
                    tip: tip,
                    spot: spot,
                    target: target,
                    size: proxy.size,
                    placement: placement(for: spot),
                    nextTitle: tip is ParentModeTip || tip is GuideTip ? "تم" : "التالي",
                    onNext: { goNext(from: tip) }
                )
                .id(spot)
            }
        }
    }

    private func placement(for spot: TipSpot) -> TipBubble.Placement {
        switch spot {
        case .word, .secondWord, .speak, .home, .parentMode: return .below
        case .folder: return .above
        case .addWord, .editWord, .guide: return .beside
        }
    }

    // MARK: - المواقف التدريبية (من دليل التواصل)

    private var targetWordIDs: Set<String> {
        Set(modeling?.activeScenario?.targetWordIDs ?? [])
    }

    /// Folders that hold a word of the running scenario.
    private var guidedFolders: [WordCategory] {
        let targets = targetWordIDs
        guard !targets.isEmpty else { return [] }
        return WordCategory.folders.filter { category in
            repository.words(in: category).contains { targets.contains($0.id) }
        }
    }

    private var isArabic: Bool { locale.identifier.lowercased().hasPrefix("ar") }

    private var folderGuidance: String? {
        let names = guidedFolders.map { isArabic ? (Self.folderStyles[$0]?.title ?? "") : $0.localizedTitle }
        guard let first = names.first else { return nil }
        if isArabic {
            return names.count == 1
                ? "افتح تصنيف \(first) للعثور على الكلمة."
                : "افتح التصنيفات: \(names.joined(separator: "، "))."
        }
        return names.count == 1
            ? "Open the \(first) category to find the word."
            : "Open these categories: \(names.joined(separator: ", "))."
    }

    // MARK: - الأزرار

    private func folderButton(_ category: WordCategory, height: CGFloat) -> some View {
        let style = Self.folderStyles[category] ?? (category.rawValue, .gray, "")
        // النصيحة على أول مجلد بس
        let isTipSpot = category == WordCategory.folders.first
        let isGuided = guidedFolders.contains(category)
        return Button {
            folder = folder == category ? nil : category
            if folder != nil { finish(FoldersTip()) } // جديد
        } label: {
            VStack(spacing: 3) {
                if let cover = picture(for: style.cover) {
                    Image(cover)
                        .resizable().scaledToFit()
                        .frame(height: height * 0.60)
                        // The covers have a white background; multiply lets the folder color show through it.
                        .blendMode(.multiply)
                        .accessibilityHidden(true)
                }
                Text(style.title).font(.headline).lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity).frame(height: height)
            .background(style.color.opacity(folder == category ? 0.20 : isGuided ? 0.12 : 0.045))
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(isGuided ? Color.orange : style.color.opacity(0.5), lineWidth: isGuided || folder == category ? 3 : 1)
            )
        }
        .accessibilityLabel(style.title)
        .accessibilityAddTraits(folder == category ? .isSelected : [])
        .tipSpot(.folder, isOn: isTipSpot)
    }

    private var toolbar: some View {
        HStack(spacing: 8) {
            if parentMode == nil {
                Button {
                    finish(ParentModeTip())
                    parentMode = ParentModeViewModel(boardRepository: repository)
                } label: {
                    Image(systemName: "figure.and.child.holdinghands")
                        .font(.system(size: 21, weight: .medium))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .background(Color(white: 0.12), in: RoundedRectangle(cornerRadius: 14))
                }
                .accessibilityLabel("وضع الوالدين")
                .tipSpot(.parentMode)
            }
            if folder != nil {
                Button {
                    finish(HomeTip()) // جديد
                    folder = nil
                } label: {
                    Image(systemName: "house.fill").frame(width: 44, height: 44)
                }
                .accessibilityLabel("اللوحة الرئيسية")
                .tipSpot(.home)
            }
            Button {
                finish(SpeakTip()) // جديد
                audio.play(sentence, voice: voice)
            } label: {
                Label("تكلم", systemImage: "speaker.wave.2.fill")
                    .font(.headline).padding(.horizontal, 12).frame(height: 48)
                    .background(Color.orange, in: Capsule())
            }
            .tipSpot(.speak)
            Button {
                _ = sentence.popLast()
            } label: {
                Image(systemName: "delete.backward").frame(width: 44, height: 44)
                    .foregroundStyle(.white).background(.black, in: Circle())
            }.accessibilityLabel("حذف آخر كلمة")
            ScrollViewReader { reader in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(sentence.indices, id: \.self) { i in
                            Text(spokenWord(sentence[i])).font(.headline).padding(8)
                                .background(.white, in: RoundedRectangle(cornerRadius: 9)).id(i)
                        }
                    }.padding(.horizontal, 6).frame(height: 54)
                }.onChange(of: sentence.count) { _, count in
                    if count > 0 { reader.scrollTo(count - 1) }
                }
            }.background(Color.black.opacity(0.035), in: RoundedRectangle(cornerRadius: 14))
        }
    }

    /// Feelings the girl says with ة. Text the caregiver typed shows exactly as typed.
    private static let girlFormIDs: Set<String> = [
        "word_happy", "word_sad", "word_scared", "word_upset", "word_tired",
        "word_sleepy", "word_hungry", "word_thirsty", "word_excited"
    ]

    private func spokenWord(_ word: BoardWord) -> String {
        guard voice == .girl, !word.hasChangedText, Self.girlFormIDs.contains(word.id) else { return word.arabicText }
        return word.arabicText + "ة"
    }

    // Original Mulberry symbols. See MulberryCredits.txt for attribution.
    private static let symbols: [String: ImageResource] = [
        "word_ball": .boardFootball, "word_pen": .boardPencil, "word_chair": .boardChair,
        "word_home": .boardHouse, "word_school": .boardSchool,
        "word_bathroom": .boardToilet, "word_car": .boardCar,
        // Additional Mulberry artwork is listed in MulberryFoodCredits.txt.
        "word_water": .boardWater, "word_milk": .boardMilk, "word_juice": .boardOrangeJuice,
        "word_bread": .boardBread, "word_rice": .boardRice, "word_chicken": .boardChickenLeg,
        "word_apple": .boardApple, "word_banana": .boardBanana, "word_dates": .boardDates,
        "word_eggs": .boardEggs, "word_cheese": .boardCheese, "word_yogurt": .boardYogurt,
        "word_phone": .boardMobilePhone, "word_bag": .boardSchoolBag, "word_food": .boardFood
    ]

    /// The bundled picture for a word ID, or nil if there isn't one.
    private func picture(for id: String) -> ImageResource? {
        voice.illustration(for: id) ?? FamilyPictures.images[id]
            ?? Self.symbols[id] ?? BoardPictures.images[id]
    }

    private func card(_ tile: BoardWord, height: CGFloat) -> some View {
        let word = spokenWord(tile)
        // نصيحة على بطاقة "أبغى"، وبعدها نصيحة على "موية"
        let isTipSpot = tile.id == "word_want"
        let isSecondTipSpot = tile.id == "word_water"
        let isEditing = parentMode?.isEditing == true
        return Button {
            if isEditing {
                finish(PickWordTip())
                parentMode?.showEditWord(tile)
                return
            }
            if isTipSpot { finish(TapWordTip()) }
            if isSecondTipSpot { finish(SecondWordTip()) }
            sentence.append(tile)
            audio.play([tile], voice: voice)
        } label: {
            VStack(spacing: 3) {
                if let data = tile.picture, let photo = UIImage(data: data) {
                    // The caregiver's photo replaces the bundled picture.
                    Image(uiImage: photo).resizable().scaledToFit().frame(height: height * 0.64)
                } else if tile.id == "word_i" {
                    Image(voice == .girl ? "BoardGirl" : "BoardBoy").resizable().scaledToFit().frame(height: height * 0.64)
                } else if let symbol = picture(for: tile.id) {
                    Image(symbol).resizable().scaledToFit().frame(height: height * 0.64)
                } else {
                    Color.clear.frame(height: height * 0.64)
                }
                Text(word).font(.system(size: min(25, height * 0.18), weight: .bold))
                    .lineLimit(1).minimumScaleFactor(0.65)
            }
            .frame(maxWidth: .infinity).frame(height: height)
            .background(.white, in: RoundedRectangle(cornerRadius: 15))
            .overlay {
                // كلمة من الموقف التدريبي
                if targetWordIDs.contains(tile.id) {
                    RoundedRectangle(cornerRadius: 15).stroke(Color.orange, lineWidth: 4)
                } else if isEditing {
                    RoundedRectangle(cornerRadius: 15).stroke(Color.orange, lineWidth: 2)
                }
            }
            .shadow(color: .black.opacity(0.07), radius: 4, y: 2)
        }
        .accessibilityLabel(word)
        .accessibilityHint(isEditing ? "تعديل الكلمة" : "")
        .accessibilityIdentifier(tile.id)
        .tipSpot(.word, isOn: isTipSpot)
        .tipSpot(.secondWord, isOn: isSecondTipSpot)
        .overlay(alignment: .topLeading) {
            // Added words can be deleted; changed built-in words can be reset.
            if isEditing, tile.isAdded || tile.hasChanges {
                Button {
                    parentMode?.showDeleteConfirmation(for: tile)
                } label: {
                    Image(systemName: tile.isAdded ? "trash.fill" : "arrow.counterclockwise")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(tile.isAdded ? .red : .orange)
                        .frame(width: 32, height: 32)
                        .background(.white.opacity(0.94), in: Circle())
                }
                .padding(6)
                .accessibilityLabel(tile.isAdded ? "حذف الكلمة" : "إرجاع الكلمة")
            }
        }
    }

}

// MARK: - أماكن النصائح

/// الأزرار اللي تطلع عندها النصائح.
nonisolated enum TipSpot: Hashable {
    case word, secondWord, speak, folder, home, parentMode
    case addWord, editWord, guide  // في وضع الوالدين
}

/// يوصل مكان كل زر للوحة، عشان تطلع النصيحة عنده.
nonisolated struct TipSpotKey: PreferenceKey {
    static var defaultValue: [TipSpot: Anchor<CGRect>] { [:] }

    static func reduce(value: inout [TipSpot: Anchor<CGRect>], nextValue: () -> [TipSpot: Anchor<CGRect>]) {
        value.merge(nextValue()) { _, new in new }
    }
}

#Preview("بنت") {
    BoardView(voice: .girl).frame(width: 1024, height: 720)
        .environment(AudioPlayer())
        .environment(BoardRepository.preview())
}
