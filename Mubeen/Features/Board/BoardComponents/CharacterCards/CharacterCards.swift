import SwiftUI

extension ChildVoice {
    // Use the base word so both forms of each adjective share a lookup.
    func illustration(for word: String) -> ImageResource? {
        guard let pair = Self.illustrations[word] else { return nil }
        return self == .girl ? pair.girl : pair.boy
    }

    private static let illustrations: [String: (boy: ImageResource, girl: ImageResource)] = [
        "word_play": (.boyPlay, .girlPlay),
        "word_sleep": (.boySleep, .girlSleep),
        "word_eat": (.boyEat, .girlEat),
        "word_drink": (.boyDrink, .girlDrink),
        "word_go": (.boyGo, .girlGo),
        "word_sit": (.boySit, .girlSit),
        "word_stand": (.boyStand, .girlStand),
        "word_listen": (.boyListen, .girlListen),
        "word_see": (.boySee, .girlSee),
        "word_read": (.boyRead, .girlRead),
        "word_draw": (.boyDraw, .girlDraw),
        "word_open": (.boyOpen, .girlOpen),
        "word_happy": (.boyHappy, .girlHappy),
        "word_sad": (.boySad, .girlSad),
        "word_scared": (.boyAfraid, .girlAfraid),
        "word_upset": (.boyUpset, .girlUpset),
        "word_tired": (.boyTired, .girlTired),
        "word_sleepy": (.boySleepy, .girlSleepy),
        "word_hungry": (.boyHungry, .girlHungry),
        "word_thirsty": (.boyThirsty, .girlThirsty),
        "word_excited": (.boyExcited, .girlExcited),
    ]
}


enum FamilyPictures {
    static let images: [String: ImageResource] = [
        "word_grandpa": .familyGrandpa,
        "word_grandma": .familyGrandma,
        "word_brother": .familyBrother,
        "word_sister": .familySister,
        "word_baby": .familyBaby
    ]
}
