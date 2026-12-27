import SwiftUI

extension ChildVoice {
    var title: LocalizedStringKey {
        switch self {
        case .girl: return "Girl"
        case .boy: return "Boy"
        }
    }
}
