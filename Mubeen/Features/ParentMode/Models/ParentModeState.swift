import Foundation

enum ParentModeScreen: Hashable {
    case board
    case addWord
    case editWord
}

/// Raw values are saved on the iPad; don't rename them.
enum ParentSpeechLevel: String, CaseIterable, Identifiable {
    case oneWord
    case twoWords
    case threeOrMore

    var id: Self { self }

    var title: String {
        switch self {
        case .oneWord:
            return String(localized: "One word")
        case .twoWords:
            return String(localized: "Two words")
        case .threeOrMore:
            return String(localized: "3 words or more")
        }
    }

    /// Modeling rule: use one word more than the child does.
    var modelingTip: String {
        switch self {
        case .oneWord:
            return String(localized: "Your child uses one word. Model two: tap “want” then “water” as you say them.")
        case .twoWords:
            return String(localized: "Your child uses two words. Model three: tap “I”, “want” and “water” as you say them.")
        case .threeOrMore:
            return String(localized: "Your child builds sentences. Keep adding one word to what they say.")
        }
    }

    var next: Self {
        switch self {
        case .oneWord:
            return .twoWords
        case .twoWords:
            return .threeOrMore
        case .threeOrMore:
            return .oneWord
        }
    }
}

enum ParentVoice: CaseIterable, Identifiable {
    case boy
    case girl

    var id: Self { self }

    var title: String {
        switch self {
        case .boy:
            return String(localized: "Boy")
        case .girl:
            return String(localized: "Girl")
        }
    }

    var imageName: String {
        switch self {
        case .boy:
            return "BoardBoy"
        case .girl:
            return "BoardGirl"
        }
    }

    var childVoice: ChildVoice {
        switch self {
        case .boy: return .boy
        case .girl: return .girl
        }
    }
}
