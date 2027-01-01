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
    // Height of the practice panel, so the cards shrink and the folders stay on screen.
    @State private var practicePanelHeight: CGFloat = 0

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
    // From the tour card after the voice card: nil = not asked yet, false = skipped.
    @AppStorage("showsTips") private var showsTips: Bool?
    // The child's level from Parent Mode; picks the practice scenario's words.
    @AppStorage("speechLevel") private var speechLevel: ParentSpeechLevel = .oneWord

    // ما تطلع أي نصيحة إلا بعد اختيار الصوت، وإذا اختار الجولة
    private var currentTip: (any Tip)? {
        guard chosenVoice != nil, showsTips == true else { return nil }
        return parentMode == nil ? tips.currentTip : parentTips.currentTip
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
        .environment(\.layoutDirection, isArabic ? .rightToLeft : .leftToRight)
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
            let panel = modeling?.activeScenario == nil ? 0 : practicePanelHeight + gap
            let height = max(100, (geo.size.height - 86 - panel - gap * 5) / CGFloat(24 / columns))
            VStack(spacing: gap) {
                toolbar
                if let scenario = modeling?.activeScenario {
                    ModelingInstructionOverlay(
                        scenario: scenario,
                        categoryGuidance: isPracticeComplete ? nil : folderGuidance,  // nothing left to find
                        isComplete: isPracticeComplete,
                        onFinish: {
                            modeling?.finish()
                            sentence.removeAll()  // start the normal board clean
                            folder = nil
                        }
                    )
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { practicePanelHeight = $0 }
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
                .id(folder)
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
                    nextTitle: nextTitle(for: tip),
                    onNext: { goNext(from: tip) }
                )
                .id(spot)
            }
        }
    }

    private func nextTitle(for tip: any Tip) -> String {
        let isLast = tip is ParentModeTip || tip is GuideTip
        if isArabic { return isLast ? "تم" : "التالي" }
        return isLast ? "Done" : "Next"
    }

    private func placement(for spot: TipSpot) -> TipBubble.Placement {
        switch spot {
        case .word, .secondWord, .speak, .home, .parentMode: return .below
        case .folder: return .above
        case .addWord, .editWord, .guide: return .beside
        }
    }

    // MARK: - المواقف التدريبية (من دليل التواصل)

    /// The scenario's words for the child's level, in the order the parent taps them.
    private var orderedTargetIDs: [String] {
        modeling?.activeScenario?.targetWordIDs(for: speechLevel) ?? []
    }

    private var targetWordIDs: Set<String> {
        Set(orderedTargetIDs)
    }

    /// True once the sentence holds the scenario's words in order (other words in between are fine).
    private var isPracticeComplete: Bool {
        var remaining = orderedTargetIDs[...]
        for word in sentence where word.id == remaining.first {
            remaining = remaining.dropFirst()
        }
        return !orderedTargetIDs.isEmpty && remaining.isEmpty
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
        let title = isArabic ? style.title : category.localizedTitle
        let isTipSpot = category == WordCategory.folders.first
        let isGuided = guidedFolders.contains(category)
        return Button {
            folder = folder == category ? nil : category
            if folder != nil { finish(FoldersTip()) } // جديد
        } label: {
            VStack(spacing: 3) {
                if let place = BoardPlace(rawValue: style.cover) {
                    place.frame(height: height * 0.60)
                } else if let cover = picture(for: style.cover) {
                    Image(cover)
                        .resizable().scaledToFit()
                        .frame(height: height * 0.60)
                        // The covers have a white background; multiply lets the folder color show through it.
                        .blendMode(.multiply)
                        .accessibilityHidden(true)
                }
                Text(title).font(.headline).lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity).frame(height: height)
            .background(style.color.opacity(folder == category ? 0.20 : isGuided ? 0.12 : 0.045))
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(isGuided ? Color.orange : style.color.opacity(0.5), lineWidth: isGuided || folder == category ? 3 : 1)
            )
        }
        .accessibilityLabel(title)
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
                .accessibilityLabel(isArabic ? "وضع الوالدين" : "Parent Mode")
                .tipSpot(.parentMode)
            }
            if folder != nil {
                Button {
                    finish(HomeTip()) // جديد
                    folder = nil
                } label: {
                    Image(systemName: "house.fill").frame(width: 44, height: 44)
                }
                .accessibilityLabel(isArabic ? "اللوحة الرئيسية" : "Main board")
                .tipSpot(.home)
            }
            Button {
                finish(SpeakTip()) // جديد
                audio.play(sentence, voice: voice)
            } label: {
                Label(isArabic ? "تكلم" : "Speak", systemImage: "speaker.wave.2.fill")
                    .font(.headline).padding(.horizontal, 12).frame(height: 48)
                    .background(Color.orange, in: Capsule())
            }
            .tipSpot(.speak)
            Button {
                _ = sentence.popLast()
            } label: {
                Image(systemName: "delete.backward").frame(width: 44, height: 44)
                    .foregroundStyle(.white).background(.black, in: Circle())
            }.accessibilityLabel(isArabic ? "حذف آخر كلمة" : "Delete last word")
            ScrollViewReader { reader in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(sentence.indices, id: \.self) { i in
                            Text(displayWord(sentence[i])).font(.headline).padding(8)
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

    private func displayWord(_ word: BoardWord) -> String {
        guard isArabic else { return word.englishText }
        guard !word.isAdded, !word.hasChangedText else { return word.arabicText }
        guard voice == .girl, Self.girlFormIDs.contains(word.id) else { return word.arabicText }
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
        let word = displayWord(tile)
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
            if folder != nil {
                finish(HomeTip())
                folder = nil
            }
            audio.play([tile], voice: voice)
        } label: {
            VStack(spacing: 3) {
                if let data = tile.picture, let photo = UIImage(data: data) {
                    // The caregiver's photo replaces the bundled picture.
                    Image(uiImage: photo).resizable().scaledToFit().frame(height: height * 0.64)
                } else if let place = BoardPlace(rawValue: tile.id) {
                    place.frame(height: height * 0.64)
                } else if tile.id == "word_friend" {
                    HStack(spacing: 0) {
                        let character = voice == .girl ? "BoardGirl" : "BoardBoy"
                        Image(character).resizable().scaledToFit()
                        BoardFriendIllustration(isGirl: voice == .girl)
                    }
                    .frame(height: height * 0.64)
                    .overlay(alignment: .top) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: height * 0.115))
                            .foregroundStyle(.red)
                            .shadow(color: .white, radius: 2)
                    }
                    .accessibilityHidden(true)
                } else if tile.id == "word_love" {
                    Image(systemName: "heart.fill")
                        .resizable().scaledToFit()
                        .foregroundStyle(.red)
                        .frame(height: height * 0.54)
                        .frame(height: height * 0.64)
                } else if tile.id == "word_i" {
                    Image(voice == .girl ? "BoardGirl" : "BoardBoy").resizable().scaledToFit().frame(height: height * 0.64)
                } else if let symbol = picture(for: tile.id) {
                    Image(symbol).resizable().scaledToFit().frame(height: height * 0.64)
                } else {
                    // A word added without a photo: a soft placeholder, so the card doesn't look broken.
                    Image(systemName: "photo")
                        .font(.system(size: height * 0.26))
                        .foregroundStyle(Color(white: 0.78))
                        .frame(height: height * 0.64)
                        .accessibilityHidden(true)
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
            .overlay(alignment: .topTrailing) {
                // Practice order: 1, 2, 3… so the parent taps the words as a sentence.
                if let step = orderedTargetIDs.firstIndex(of: tile.id) {
                    Text("\(step + 1)")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 26, height: 26)
                        .background(Color.orange, in: Circle())
                        .padding(6)
                        .accessibilityHidden(true)
                }
            }
        }
        .accessibilityLabel(word)
        .accessibilityHint(isEditing ? (isArabic ? "تعديل الكلمة" : "Edit word") : "")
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
                        .frame(width: 44, height: 44)  // a 44 pt tap area around the small circle
                        .contentShape(Rectangle())
                }
                .padding(2)
                .accessibilityLabel(tile.isAdded ? (isArabic ? "حذف الكلمة" : "Delete word") : (isArabic ? "إرجاع الكلمة" : "Reset word"))
            }
        }
    }

}

private struct BoardFriendIllustration: View {
    let isGirl: Bool

    var body: some View {
        if isGirl {
            girlFriend
        } else {
            Image("BoardBoy").resizable().scaledToFit()
                .overlay {
                    Canvas { context, size in
                        // Coordinates match the original 680 × 1350 BoardBoy artwork.
                        context.scaleBy(x: size.width / 680, y: size.height / 1350)
                        func polygon(_ points: [CGPoint]) -> Path {
                            var path = Path()
                            path.addLines(points)
                            path.closeSubpath()
                            return path
                        }
                        // Preserve the original face, ears and hands.
                        let mask = polygon([.init(x: 0,y: 0), .init(x: 680,y: 0), .init(x: 680,y: 510),
                                            .init(x: 583,y: 510), .init(x: 566,y: 441), .init(x: 492,y: 308),
                                            .init(x: 330,y: 294), .init(x: 195,y: 312), .init(x: 115,y: 439),
                                            .init(x: 88,y: 500), .init(x: 0,y: 500)])
                        context.fill(mask, with: .color(.white))
                        var hair = Path()
                        hair.move(to: .init(x: 113,y: 451))
                        hair.addCurve(to: .init(x: 413,y: 76), control1: .init(x: 12,y: 176), control2: .init(x: 227,y: 48))
                        hair.addCurve(to: .init(x: 565,y: 450), control1: .init(x: 585,y: 94), control2: .init(x: 636,y: 307))
                        hair.addQuadCurve(to: .init(x: 518,y: 444), control: .init(x: 546,y: 432))
                        hair.addQuadCurve(to: .init(x: 423,y: 223), control: .init(x: 526,y: 342))
                        hair.addQuadCurve(to: .init(x: 177,y: 325), control: .init(x: 343,y: 320))
                        hair.addQuadCurve(to: .init(x: 159,y: 441), control: .init(x: 180,y: 363))
                        hair.addQuadCurve(to: .init(x: 113,y: 451), control: .init(x: 134,y: 432))
                        context.fill(hair, with: .color(Color(red: 0.34, green: 0.20, blue: 0.13)))
                        context.stroke(hair, with: .color(.black), style: StrokeStyle(lineWidth: 13, lineJoin: .round))
                        var shirt = Path()
                        shirt.move(to: .init(x: 260,y: 614))
                        shirt.addQuadCurve(to: .init(x: 425,y: 614), control: .init(x: 340,y: 710))
                        shirt.addCurve(to: .init(x: 558,y: 793), control1: .init(x: 484,y: 645), control2: .init(x: 528,y: 730))
                                                shirt.addQuadCurve(to: .init(x: 551,y: 865), control: .init(x: 580,y: 839))
                                                shirt.addCurve(to: .init(x: 128,y: 865), control1: .init(x: 483,y: 912), control2: .init(x: 198,y: 912))
                                                shirt.addQuadCurve(to: .init(x: 121,y: 793), control: .init(x: 104,y: 839))
                                                shirt.addCurve(to: .init(x: 260,y: 614), control1: .init(x: 155,y: 724), control2: .init(x: 202,y: 644))
                        context.blendMode = .multiply
                        context.fill(shirt, with: .color(.cyan))
                    }
                }
                .compositingGroup()
        }
    }

    private var girlFriend: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / 80, y: size.height / 150)
            let ink = Color(red: 0.12, green: 0.08, blue: 0.07)
            let hair = Color(red: 0.34, green: 0.19, blue: 0.12)
            let skin = Color(red: 0.84, green: 0.57, blue: 0.39)
            let teal = Color(red: 0.14, green: 0.64, blue: 0.59)
            let gold = Color(red: 1, green: 0.76, blue: 0.27)
            func draw(_ path: Path, _ color: Color, _ line: CGFloat = 1.6) {
                context.fill(path, with: .color(color))
                if line > 0 { context.stroke(path, with: .color(ink), lineWidth: line) }
            }
            func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color, _ line: CGFloat = 1.6) {
                draw(Path(ellipseIn: CGRect(x: x, y: y, width: w, height: h)), color, line)
            }
            if isGirl { oval(7, 17, 66, 61, hair) }
            for x: CGFloat in [22, 42] {
                draw(Path(roundedRect: CGRect(x: x, y: 99, width: 16, height: 39), cornerRadius: 5), isGirl ? skin : hair)
                oval(x - 1, 132, 18, 12, gold)
            }
            for x: CGFloat in [12, 56] {
                oval(x, 71, 12, 34, teal)
                oval(x, 99, 12, 12, skin)
            }
            draw(Path(roundedRect: CGRect(x: 20, y: 66, width: 40, height: 43), cornerRadius: 10), teal)
            if isGirl {
                draw(Path(roundedRect: CGRect(x: 17, y: 98, width: 46, height: 20), cornerRadius: 7), gold)
            }
            oval(33, 62, 14, 12, skin)
            for x: CGFloat in [6, 62] { oval(x, 40, 12, 13, skin) }
            oval(11, 11, 58, 57, skin)
            var fringe = Path()
            fringe.move(to: CGPoint(x: 10, y: 40))
            fringe.addCurve(to: CGPoint(x: 70, y: 40), control1: CGPoint(x: 2, y: -4), control2: CGPoint(x: 78, y: -4))
            fringe.addQuadCurve(to: CGPoint(x: 47, y: 22), control: CGPoint(x: 55, y: 35))
            fringe.addQuadCurve(to: CGPoint(x: 10, y: 40), control: CGPoint(x: 34, y: 36))
            draw(fringe, hair)
            if isGirl { oval(13, 23, 12, 6, gold) }
            for x: CGFloat in [25, 47] {
                oval(x, 39, 8, 11, ink, 0)
                oval(x + 1, 40, 3, 3, .white, 0)
                oval(x - 5, 51, 8, 4, .pink.opacity(0.35), 0)
            }
            var smile = Path()
            smile.move(to: CGPoint(x: 34, y: 55))
            smile.addQuadCurve(to: CGPoint(x: 46, y: 55), control: CGPoint(x: 40, y: 61))
            context.stroke(smile, with: .color(ink), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
            draw(Path(roundedRect: CGRect(x: 21, y: 84, width: 38, height: 6), cornerRadius: 1), .white, 0)
        }
        .aspectRatio(80.0 / 150.0, contentMode: .fit)
    }
}

// Large, distinct silhouettes for the place cards and the Places cover.
private enum BoardPlace: String, View {
    case home = "word_home"
    case bedroom = "word_my_room"
    case kitchen = "word_kitchen"
    case hospital = "word_hospital"

    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / 120, y: size.height / 100)
            let ink = Color(red: 0.13, green: 0.19, blue: 0.26)
            let sky = Color(red: 0.54, green: 0.85, blue: 0.98)
            func paint(_ path: Path, _ color: Color, _ width: CGFloat = 3) {
                context.fill(path, with: .color(color))
                if width > 0 {
                    context.stroke(path, with: .color(ink), style: StrokeStyle(lineWidth: width, lineJoin: .round))
                }
            }
            func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color, _ radius: CGFloat = 2, _ line: CGFloat = 3) {
                paint(Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: radius), color, line)
            }
            switch self {
            case .home:
                box(20, 39, 80, 54, Color(red: 1, green: 0.89, blue: 0.60))
                box(80, 13, 13, 24, .orange)
                var roof = Path()
                roof.move(to: CGPoint(x: 5, y: 44))
                for (x, y): (CGFloat, CGFloat) in [(60, 5), (115, 44), (106, 53), (60, 21), (14, 53)] {
                    roof.addLine(to: CGPoint(x: x, y: y))
                }
                roof.closeSubpath()
                paint(roof, Color(red: 0.93, green: 0.27, blue: 0.16), 4)
                box(48, 55, 24, 38, .brown)
                box(64, 73, 4, 4, .yellow, 2, 0)
                for x: CGFloat in [26, 78] { box(x, 55, 16, 18, sky) }
            case .bedroom:
                box(12, 7, 96, 76, Color(red: 1, green: 0.94, blue: 0.8), 6, 2)
                box(49, 14, 29, 27, sky)
                box(62, 14, 3, 27, ink, 0, 0)
                box(49, 26, 29, 3, ink, 0, 0)
                box(82, 61, 31, 31, .orange)
                box(95, 43, 5, 17, ink, 0, 0)
                box(86, 30, 23, 16, .yellow, 5)
                box(6, 35, 10, 58, .brown)
                box(16, 45, 28, 15, .white, 7)
                box(16, 58, 72, 22, .white, 5)
                box(39, 53, 50, 29, .blue, 6)
                box(10, 79, 81, 8, .brown)
                box(81, 86, 9, 8, .brown)
            case .kitchen:
                // Fridge beside a stove with a steaming pot.
                box(5, 8, 39, 85, sky, 5)
                box(5, 37, 39, 3, ink, 0, 0)
                box(33, 20, 4, 12, ink, 2, 0)
                box(33, 46, 4, 19, ink, 2, 0)
                box(48, 45, 67, 48, .white, 4)
                box(47, 43, 69, 5, ink, 2, 0)
                for x: CGFloat in [56, 70, 84, 98] { box(x, 51, 7, 7, ink, 4, 0) }
                box(55, 62, 53, 25, ink, 4, 0)
                box(61, 70, 41, 12, sky, 2, 0)
                box(54, 29, 55, 5, ink, 2, 0)
                box(62, 24, 39, 19, .orange, 6)
                box(76, 17, 11, 6, ink, 3, 0)
                box(59, 22, 45, 5, .orange, 2, 2)
                for x: CGFloat in [71, 81, 91] {
                    var steam = Path()
                    steam.move(to: CGPoint(x: x, y: 13))
                    steam.addCurve(to: CGPoint(x: x, y: 3), control1: CGPoint(x: x - 6, y: 10), control2: CGPoint(x: x + 6, y: 6))
                    context.stroke(steam, with: .color(ink), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                }
            case .hospital:
                box(5, 33, 110, 60, sky)
                box(34, 7, 52, 86, .white)
                for x: CGFloat in [12, 93] {
                    for y: CGFloat in [41, 58, 75] { box(x, y, 15, 10, .white, 1, 2) }
                }
                box(54, 15, 12, 35, .red, 1, 0)
                box(42.5, 26.5, 35, 12, .red, 1, 0)
                box(43, 64, 34, 29, sky)
                box(58.5, 64, 3, 29, ink, 0, 0)
                box(39, 57, 42, 8, .red)
            }
        }
        .aspectRatio(1.2, contentMode: .fit)
        .accessibilityHidden(true)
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
