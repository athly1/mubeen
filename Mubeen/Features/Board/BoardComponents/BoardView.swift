import SwiftUI

struct BoardView: View {
    var voice: ChildVoice
    @Environment(AudioPlayer.self) private var audio
    // The words, from words.json plus the caregiver's changes. Never copied here.
    @Environment(BoardRepository.self) private var repository
    @State private var sentence: [BoardWord] = []
    @State private var folder: WordCategory?
    @State private var showingParentMode = false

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
        GeometryReader { geo in
            let columns = geo.size.width >= 700 ? 6 : 3
            let gap: CGFloat = columns == 6 ? 14 : 8
            let height = max(100, (geo.size.height - 86 - gap * 5) / CGFloat(24 / columns))
            VStack(spacing: gap) {
                toolbar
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
                            let style = Self.folderStyles[category] ?? (category.rawValue, .gray, "")
                            Button {
                                folder = folder == category ? nil : category
                            } label: {
                                VStack(spacing: 3) {
                                    if let cover = picture(for: style.cover) {
                                        Image(cover)
                                            .resizable().scaledToFit()
                                            .frame(height: height * 0.60)
                                            .accessibilityHidden(true)
                                    }
                                    Text(style.title).font(.headline).lineLimit(1).minimumScaleFactor(0.7)
                                }
                                .frame(maxWidth: .infinity).frame(height: height)
                                .background(style.color.opacity(folder == category ? 0.20 : 0.045))
                                .clipShape(RoundedRectangle(cornerRadius: 15))
                                .overlay(RoundedRectangle(cornerRadius: 15).stroke(style.color.opacity(0.5), lineWidth: folder == category ? 3 : 1))
                            }
                            .accessibilityLabel(style.title)
                            .accessibilityAddTraits(folder == category ? .isSelected : [])
                        }
                    }.padding(5)
                }
            }.padding(gap)
        }
        .background(Color(white: 0.98))
        .foregroundStyle(Color(white: 0.12))
        .buttonStyle(.plain)
        .sheet(isPresented: $showingParentMode) {
            ParentModeView()
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    private var toolbar: some View {
        HStack(spacing: 8) {
            Button {
                showingParentMode = true
            } label: {
                Image(systemName: "figure.and.child.holdinghands")
                    .font(.system(size: 21, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(Color(white: 0.12), in: RoundedRectangle(cornerRadius: 14))
            }
            .accessibilityLabel("وضع الوالدين")
            if folder != nil {
                Button { folder = nil } label: { Image(systemName: "house.fill").frame(width: 44, height: 44) }
                    .accessibilityLabel("اللوحة الرئيسية")
            }
            Button {
                audio.play(sentence, voice: voice)
            } label: {
                Label("تكلم", systemImage: "speaker.wave.2.fill")
                    .font(.headline).padding(.horizontal, 12).frame(height: 48)
                    .background(Color.orange, in: Capsule())
            }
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
        return Button {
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
            .shadow(color: .black.opacity(0.07), radius: 4, y: 2)
        }
        .accessibilityLabel(word)
        .accessibilityIdentifier(tile.id)
    }

}

#Preview("بنت") {
    BoardView(voice: .girl).frame(width: 1024, height: 720)
        .environment(AudioPlayer())
        .environment(BoardRepository.preview())
}
