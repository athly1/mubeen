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

    // التسلسل: أبغى، ثم تكلم، ثم المجلد، ثم البيت، ثم وضع الوالدين
    @State private var tips = TipGroup(.ordered) {
        TapWordTip()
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
        // النصيحة تطلع فوق اللوحة بدون ما تحجز الضغطات
        .overlayPreferenceValue(TipSpotKey.self) { spots in
            GeometryReader { proxy in
                tipLayer(spots, proxy)
            }
            .environment(\.layoutDirection, .leftToRight)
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

    /// يختار النصيحة الحالية ويحطها عند مكانها.
    @ViewBuilder
    private func tipLayer(_ spots: [TipSpot: Anchor<CGRect>], _ proxy: GeometryProxy) -> some View {
        if let tip = currentTip as? TapWordTip, let spot = spots[.word] {
            bubble(tip, at: proxy[spot], in: proxy.size)
        } else if let tip = currentTip as? SpeakTip, let spot = spots[.speak] {
            bubble(tip, at: proxy[spot], in: proxy.size)
        } else if let tip = currentTip as? FoldersTip, let spot = spots[.folder] {
            bubble(tip, at: proxy[spot], in: proxy.size, above: true)
        } else if let tip = currentTip as? HomeTip, let spot = spots[.home] {
            bubble(tip, at: proxy[spot], in: proxy.size)
        } else if let tip = currentTip as? ParentModeTip, let spot = spots[.parentMode] {
            TipBubble(tip: tip, spot: .parentMode, target: proxy[spot], size: proxy.size)
        } else if let tip = currentTip as? AddWordTip, let spot = spots[.addWord] {
            TipBubble(tip: tip, spot: .addWord, target: proxy[spot], size: proxy.size, isBeside: true)
        } else if let tip = currentTip as? EditWordTip, let spot = spots[.editWord] {
            TipBubble(tip: tip, spot: .editWord, target: proxy[spot], size: proxy.size, isBeside: true)
        } else if parentMode?.isEditing == true, let tip = currentTip as? PickWordTip, let spot = spots[.word] {
            bubble(tip, at: proxy[spot], in: proxy.size)
        } else if let tip = currentTip as? GuideTip, let spot = spots[.guide] {
            TipBubble(tip: tip, spot: .guide, target: proxy[spot], size: proxy.size, isBeside: true)
        }
    }

    /// فقاعة أبل الجاهزة (TipView)، تحت الزر أو فوقه.
    private func bubble<T: Tip>(_ tip: T, at target: CGRect, in size: CGSize, above: Bool = false) -> some View {
        let room = min(target.midX, size.width - target.midX) * 2 - 16
        let width = max(200, min(320, room))
        let x = min(max(target.midX - width / 2, 8), size.width - width - 8)
        return TipView(tip, arrowEdge: above ? .bottom : .top)
            .tipBackground(Color.white)
            .environment(\.layoutDirection, .rightToLeft)
            .shadow(color: .black.opacity(0.2), radius: 10, y: 3)
            .fixedSize(horizontal: false, vertical: true)
            .frame(width: width)
            .frame(height: above ? max(0, target.minY - 4) : nil, alignment: .bottom)
            .offset(x: x, y: above ? 0 : target.maxY + 4)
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
        .anchorPreference(key: TipSpotKey.self, value: .bounds) { isTipSpot ? [.folder: $0] : [:] }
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
                .anchorPreference(key: TipSpotKey.self, value: .bounds) { [.home: $0] }
            }
            Button {
                finish(SpeakTip()) // جديد
                audio.play(sentence, voice: voice)
            } label: {
                Label("تكلم", systemImage: "speaker.wave.2.fill")
                    .font(.headline).padding(.horizontal, 12).frame(height: 48)
                    .background(Color.orange, in: Capsule())
            }
            .anchorPreference(key: TipSpotKey.self, value: .bounds) { [.speak: $0] }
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
        // النصيحة على بطاقة "أبغى" بس
        let isTipSpot = tile.id == "word_want"
        let isEditing = parentMode?.isEditing == true
        return Button {
            if isEditing {
                finish(PickWordTip())
                parentMode?.showEditWord(tile)
                return
            }
            if isTipSpot { finish(TapWordTip()) } // جديد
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
        .anchorPreference(key: TipSpotKey.self, value: .bounds) { isTipSpot ? [.word: $0] : [:] }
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
    case word, speak, folder, home, parentMode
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
