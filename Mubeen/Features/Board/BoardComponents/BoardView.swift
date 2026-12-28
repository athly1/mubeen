import SwiftUI

enum BoardCharacter: String {
    case boy = "BoardBoy"
    case girl = "BoardGirl"
}

struct BoardView: View {
    var character: BoardCharacter
    @State private var sentence: [String] = []
    @State private var folder: Int?
    @State private var showingParentMode = false

    private let core = ["أنا","أنت","هذا","هنا","موية","أبغى",
                        "أكثر","ما","زيادة","خلصت","أكل","ساعدني",
                        "إيه","لا","بس","هذاك","تعبان","يعورني"]
    private let groups: [(title: String, color: Color, cover: String, words: [String])] = [
        ("الأشخاص", .pink, "ماما", ["ماما","بابا","أخوي","أختي","جدي","جدتي","البيبي","صديقي","معلمتي","دكتور"]),
        ("المشاعر", .purple, "متحمس", ["مبسوط","حزين","خايف","زعلان","تعبان","نعسان","جوعان","عطشان","متحمس"]),
        ("الأفعال", .indigo, "أروح", ["ألعب","أنام","آكل","أشرب","أروح","أقعد","أوقف","أسمع","أشوف","أقرا","أرسم","أفتح"]),
        ("الأماكن", .purple.opacity(0.7), "البيت", ["البيت","المدرسة","الحديقة","الحمام","المطبخ","غرفتي","المستشفى","السوق","السيارة"]),
        ("الأشياء", .blue, "كورة", ["لعبة","كورة","كتاب","قلم","جوال","شنطة","كرسي","ملابس","جزمة"]),
        ("الأكل", .orange, "تفاح", ["موية","حليب","عصير","خبز","رز","دجاج","تفاح","موز","تمر","بيض","جبن","زبادي"])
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
                        ForEach(0..<18, id: \.self) { index in
                            let words = folder.map { groups[$0].words } ?? core
                            if index < words.count {
                                card(words[index], height: height)
                            } else if columns == 6 {
                                Color.clear.frame(height: height)
                            }
                        }
                        ForEach(groups.indices, id: \.self) { i in
                            let group = groups[i]
                            Button {
                                folder = folder == i ? nil : i
                            } label: {
                                VStack(spacing: 3) {
                                    if let cover = picture(for: group.cover) {
                                        Image(cover)
                                            .resizable().scaledToFit()
                                            .frame(height: height * 0.60)
                                            .accessibilityHidden(true)
                                    }
                                    Text(group.title).font(.headline).lineLimit(1).minimumScaleFactor(0.7)
                                }
                                .frame(maxWidth: .infinity).frame(height: height)
                                .background(group.color.opacity(folder == i ? 0.20 : 0.045))
                                .clipShape(RoundedRectangle(cornerRadius: 15))
                                .overlay(RoundedRectangle(cornerRadius: 15).stroke(group.color.opacity(0.5), lineWidth: folder == i ? 3 : 1))
                            }
                            .accessibilityLabel(group.title)
                            .accessibilityAddTraits(folder == i ? .isSelected : [])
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
                // fix this with the real audio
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
                            Text(sentence[i]).font(.headline).padding(8)
                                .background(.white, in: RoundedRectangle(cornerRadius: 9)).id(i)
                        }
                    }.padding(.horizontal, 6).frame(height: 54)
                }.onChange(of: sentence.count) { _, count in
                    if count > 0 { reader.scrollTo(count - 1) }
                }
            }.background(Color.black.opacity(0.035), in: RoundedRectangle(cornerRadius: 14))
        }
    }

    private func spokenWord(_ word: String) -> String {
        guard character == .girl else { return word }
        switch word {
        case "مبسوط", "حزين", "خايف", "زعلان", "تعبان", "نعسان", "جوعان", "عطشان", "متحمس":
            return word + "ة"
        default:
            return word
        }
    }

    // Original Mulberry symbols. See MulberryCredits.txt for attribution.
    private static let symbols: [String: ImageResource] = [
        "كورة": .boardFootball, "قلم": .boardPencil, "كرسي": .boardChair,
        "البيت": .boardHouse, "المدرسة": .boardSchool,
        "الحمام": .boardToilet, "السيارة": .boardCar,
        // Additional Mulberry artwork is listed in MulberryFoodCredits.txt.
        "موية": .boardWater, "حليب": .boardMilk, "عصير": .boardOrangeJuice,
        "خبز": .boardBread, "رز": .boardRice, "دجاج": .boardChickenLeg,
        "تفاح": .boardApple, "موز": .boardBanana, "تمر": .boardDates,
        "بيض": .boardEggs, "جبن": .boardCheese, "زبادي": .boardYogurt,
        "جوال": .boardMobilePhone, "شنطة": .boardSchoolBag, "أكل": .boardFood
    ]

    private func picture(for key: String) -> ImageResource? {
        character.illustration(for: key) ?? FamilyPictures.images[key]
            ?? Self.symbols[key] ?? BoardPictures.images[key]
    }

    private func card(_ key: String, height: CGFloat) -> some View {
        let word = spokenWord(key)
        let picture = picture(for: key)
        return Button {
            sentence.append(word)
        } label: {
            VStack(spacing: 3) {
                if word == "أنا" {
                    Image(character.rawValue).resizable().scaledToFit().frame(height: height * 0.64)
                } else if let symbol = picture {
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
        }.accessibilityLabel(word)
    }

}

#Preview("بنت") {
    BoardView(character: .girl).frame(width: 1024, height: 720)
}
