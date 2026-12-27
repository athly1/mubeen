import SwiftUI

enum VoiceChoice: String, CaseIterable, Identifiable {
    case girl
    case boy

    var id: String { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .girl: return "Girl"
        case .boy: return "Boy"
        }
    }
}
