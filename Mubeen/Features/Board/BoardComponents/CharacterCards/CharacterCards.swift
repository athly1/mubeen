import SwiftUI

extension BoardCharacter {
    // Use the base word so both forms of each adjective share a lookup.
    func illustration(for word: String) -> ImageResource? {
        guard let pair = Self.illustrations[word] else { return nil }
        return self == .girl ? pair.girl : pair.boy
    }

    private static let illustrations: [String: (boy: ImageResource, girl: ImageResource)] = [
        "ألعب": (.boyPlay, .girlPlay),
        "أنام": (.boySleep, .girlSleep),
        "آكل": (.boyEat, .girlEat),
        "أشرب": (.boyDrink, .girlDrink),
        "أروح": (.boyGo, .girlGo),
        "أقعد": (.boySit, .girlSit),
        "أوقف": (.boyStand, .girlStand),
        "أسمع": (.boyListen, .girlListen),
        "أشوف": (.boySee, .girlSee),
        "أقرا": (.boyRead, .girlRead),
        "أرسم": (.boyDraw, .girlDraw),
        "أفتح": (.boyOpen, .girlOpen),
        "مبسوط": (.boyHappy, .girlHappy),
        "حزين": (.boySad, .girlSad),
        "خايف": (.boyAfraid, .girlAfraid),
        "زعلان": (.boyUpset, .girlUpset),
        "تعبان": (.boyTired, .girlTired),
        "نعسان": (.boySleepy, .girlSleepy),
        "جوعان": (.boyHungry, .girlHungry),
        "عطشان": (.boyThirsty, .girlThirsty),
        "متحمس": (.boyExcited, .girlExcited),
    ]
}


enum FamilyPictures {
    static let images: [String: ImageResource] = [
        "جدي": .familyGrandpa,
        "جدتي": .familyGrandma,
        "أخوي": .familyBrother,
        "أختي": .familySister,
        "البيبي": .familyBaby
    ]
}
