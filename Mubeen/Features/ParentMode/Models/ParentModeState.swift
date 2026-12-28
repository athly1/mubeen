import Foundation

enum ParentModeScreen: Hashable {
    case board
    case addWord
    case editWord
}

enum ParentSpeechLevel: CaseIterable, Identifiable {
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

    var boardCharacter: BoardCharacter {
        switch self {
        case .boy:
            return .boy
        case .girl:
            return .girl
        }
    }

    var childVoice: ChildVoice {
        switch self {
        case .boy: return .boy
        case .girl: return .girl
        }
    }
}
