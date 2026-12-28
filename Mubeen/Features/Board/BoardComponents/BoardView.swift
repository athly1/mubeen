import SwiftUI

enum BoardCharacter: String {
    case boy = "BoardBoy"
    case girl = "BoardGirl"
}

// IDs match the shared words.json and stay the same for both characters.
struct BoardCardWord: Identifiable {
    let id: String
    let arabicText: String
}

struct BoardView: View {
    @Environment(\.locale) private var locale
    @Environment(AudioPlayer.self) private var audioPlayer
    @Environment(BoardRepository.self) private var boardRepository
    @Environment(ModelingCoordinator.self) private var modelingCoordinator
    @Environment(ModelingScenarioRepository.self) private var scenarioRepository

    var character: BoardCharacter
    @State private var sentence: [BoardCardWord] = []
    @State private var folder: Int?
    @State private var showingParentMode = false

    private let core: [BoardCardWord] = [
        .init(id: "word_i", arabicText: "أنا"),
        .init(id: "word_you", arabicText: "أنت"),
        .init(id: "word_this", arabicText: "هذا"),
        .init(id: "word_here", arabicText: "هنا"),
        .init(id: "word_water", arabicText: "موية"),
        .init(id: "word_want", arabicText: "أبغى"),
        .init(id: "word_more", arabicText: "أكثر"),
        .init(id: "word_not", arabicText: "ما"),
        .init(id: "word_extra", arabicText: "زيادة"),
        .init(id: "word_finished", arabicText: "خلصت"),
        .init(id: "word_food", arabicText: "أكل"),
        .init(id: "word_help", arabicText: "ساعدني"),
        .init(id: "word_yes", arabicText: "إيه"),
        .init(id: "word_no", arabicText: "لا"),
        .init(id: "word_enough", arabicText: "بس"),
        .init(id: "word_that", arabicText: "هذاك"),
        .init(id: "word_tired", arabicText: "تعبان"),
        .init(id: "word_hurts", arabicText: "يعورني")
    ]
    private let groups: [(title: String, color: Color, cover: String, words: [BoardCardWord])] = [
        ("الأشخاص", .pink, "ماما", [
            .init(id: "word_mom", arabicText: "ماما"),
            .init(id: "word_dad", arabicText: "بابا"),
            .init(id: "word_brother", arabicText: "أخوي"),
            .init(id: "word_sister", arabicText: "أختي"),
            .init(id: "word_grandpa", arabicText: "جدي"),
            .init(id: "word_grandma", arabicText: "جدتي"),
            .init(id: "word_baby", arabicText: "البيبي"),
            .init(id: "word_friend", arabicText: "صديقي"),
            .init(id: "word_teacher", arabicText: "معلمتي"),
            .init(id: "word_doctor", arabicText: "دكتور")
        ]),
        ("المشاعر", .purple, "متحمس", [
            .init(id: "word_happy", arabicText: "مبسوط"),
            .init(id: "word_sad", arabicText: "حزين"),
            .init(id: "word_scared", arabicText: "خايف"),
            .init(id: "word_upset", arabicText: "زعلان"),
            .init(id: "word_tired", arabicText: "تعبان"),
            .init(id: "word_sleepy", arabicText: "نعسان"),
            .init(id: "word_hungry", arabicText: "جوعان"),
            .init(id: "word_thirsty", arabicText: "عطشان"),
            .init(id: "word_excited", arabicText: "متحمس")
        ]),
        ("الأفعال", .indigo, "أروح", [
            .init(id: "word_play", arabicText: "ألعب"),
            .init(id: "word_sleep", arabicText: "أنام"),
            .init(id: "word_eat", arabicText: "آكل"),
            .init(id: "word_drink", arabicText: "أشرب"),
            .init(id: "word_go", arabicText: "أروح"),
            .init(id: "word_sit", arabicText: "أقعد"),
            .init(id: "word_stand", arabicText: "أوقف"),
            .init(id: "word_listen", arabicText: "أسمع"),
            .init(id: "word_see", arabicText: "أشوف"),
            .init(id: "word_read", arabicText: "أقرا"),
            .init(id: "word_draw", arabicText: "أرسم"),
            .init(id: "word_open", arabicText: "أفتح")
        ]),
        ("الأماكن", .purple.opacity(0.7), "البيت", [
            .init(id: "word_home", arabicText: "البيت"),
            .init(id: "word_school", arabicText: "المدرسة"),
            .init(id: "word_park", arabicText: "الحديقة"),
            .init(id: "word_bathroom", arabicText: "الحمام"),
            .init(id: "word_kitchen", arabicText: "المطبخ"),
            .init(id: "word_my_room", arabicText: "غرفتي"),
            .init(id: "word_hospital", arabicText: "المستشفى"),
            .init(id: "word_market", arabicText: "السوق"),
            .init(id: "word_car", arabicText: "السيارة")
        ]),
        ("الأشياء", .blue, "كورة", [
            .init(id: "word_toy", arabicText: "لعبة"),
            .init(id: "word_ball", arabicText: "كورة"),
            .init(id: "word_book", arabicText: "كتاب"),
            .init(id: "word_pen", arabicText: "قلم"),
            .init(id: "word_phone", arabicText: "جوال"),
            .init(id: "word_bag", arabicText: "شنطة"),
            .init(id: "word_chair", arabicText: "كرسي"),
            .init(id: "word_clothes", arabicText: "ملابس"),
            .init(id: "word_shoes", arabicText: "جزمة")
        ]),
        ("الأكل", .orange, "تفاح", [
            .init(id: "word_water", arabicText: "موية"),
            .init(id: "word_milk", arabicText: "حليب"),
            .init(id: "word_juice", arabicText: "عصير"),
            .init(id: "word_bread", arabicText: "خبز"),
            .init(id: "word_rice", arabicText: "رز"),
            .init(id: "word_chicken", arabicText: "دجاج"),
            .init(id: "word_apple", arabicText: "تفاح"),
            .init(id: "word_banana", arabicText: "موز"),
            .init(id: "word_dates", arabicText: "تمر"),
            .init(id: "word_eggs", arabicText: "بيض"),
            .init(id: "word_cheese", arabicText: "جبن"),
            .init(id: "word_yogurt", arabicText: "زبادي")
        ])
    ]

    private var activeGuidedCategoryIndexes: Set<Int> {
        guard let targetWordIDs = modelingCoordinator.activeScenario?.targetWordIDs else {
            return []
        }

        let targetIDs = Set(targetWordIDs)
        return Set(groups.indices.filter { index in
            !targetIDs.isDisjoint(with: groups[index].words.map(\.id))
        })
    }

    private var categoryGuidance: String? {
        guard !activeGuidedCategoryIndexes.isEmpty else { return nil }

        let names = activeGuidedCategoryIndexes
            .sorted()
            .map { categoryTitle(for: groups[$0].title) }

        if isArabic {
            if names.count == 1 {
                return "افتح تصنيف \(names[0]) للعثور على الكلمة."
            }
            return "افتح التصنيفات: \(names.joined(separator: "، "))."
        }

        if names.count == 1 {
            return "Open the \(names[0]) category to find the word."
        }
        return "Open these categories: \(names.joined(separator: ", "))."
    }

    private var isArabic: Bool {
        locale.identifier.lowercased().hasPrefix("ar")
    }

    private func categoryTitle(for arabicTitle: String) -> String {
        guard !isArabic else { return arabicTitle }

        switch arabicTitle {
        case "الأشخاص": return "People"
        case "المشاعر": return "Feelings"
        case "الأفعال": return "Actions"
        case "الأماكن": return "Places"
        case "الأشياء": return "Things"
        case "الأكل": return "Food"
        default: return arabicTitle
        }
    }

    var body: some View {
        GeometryReader { geo in
            let columns = geo.size.width >= 700 ? 6 : 3
            let gap: CGFloat = columns == 6 ? 14 : 8
            let height = max(100, (geo.size.height - 86 - gap * 5) / CGFloat(24 / columns))
            VStack(spacing: gap) {
                toolbar
                if let scenario = modelingCoordinator.activeScenario {
                    ModelingInstructionOverlay(
                        scenario: scenario,
                        categoryGuidance: categoryGuidance,
                        onFinish: modelingCoordinator.finish
                    )
                    .frame(maxWidth: .infinity)
                }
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
                            let isGuidedCategory = activeGuidedCategoryIndexes.contains(i)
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
                                .background(group.color.opacity(folder == i ? 0.20 : isGuidedCategory ? 0.12 : 0.045))
                                .clipShape(RoundedRectangle(cornerRadius: 15))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 15)
                                        .stroke(
                                            isGuidedCategory ? AppColors.warmOrange : group.color.opacity(0.5),
                                            lineWidth: isGuidedCategory || folder == i ? 3 : 1
                                        )
                                }
                            }
                            .accessibilityLabel(group.title)
                            .accessibilityHint(isGuidedCategory ? (isArabic ? "افتح هذا التصنيف للعثور على كلمة مستهدفة" : "Open this category to find a target word") : "")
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
            ParentModeView(
                repository: boardRepository,
                modelingCoordinator: modelingCoordinator,
                scenarios: scenarioRepository.scenarios
            )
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
                audioPlayer.play(ids: sentence.map(\.id), voice: childVoice)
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
                            Text(spokenWord(sentence[i].arabicText)).font(.headline).padding(8)
                                .background(.white, in: RoundedRectangle(cornerRadius: 9)).id(i)
                        }
                    }.padding(.horizontal, 6).frame(height: 54)
                }.onChange(of: sentence.count) { _, count in
                    if count > 0 {
                        withAnimation(.easeOut(duration: 0.2)) {
                            reader.scrollTo(count - 1, anchor: .trailing)
                        }
                    }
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

    private func card(_ item: BoardCardWord, height: CGFloat) -> some View {
        let key = item.arabicText
        let word = spokenWord(key)
        let picture = picture(for: key)
        let isHighlighted = modelingCoordinator.activeScenario?.targetWordIDs.contains(item.id) == true
        return Button {
            sentence.append(item)
            audioPlayer.play(ids: [item.id], voice: childVoice)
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
            .overlay {
                RoundedRectangle(cornerRadius: 15)
                    .stroke(isHighlighted ? Color.orange : .clear, lineWidth: isHighlighted ? 4 : 0)
            }
        }
        .accessibilityLabel(word)
        .accessibilityIdentifier(item.id)
    }

    private var childVoice: ChildVoice {
        character == .girl ? .girl : .boy
    }

}

#Preview("بنت") {
    BoardView(character: .girl).frame(width: 1024, height: 720)
}
