import Foundation

enum WordCategory: String, Codable, CaseIterable, Identifiable {
    case people
    case feelings
    case actions
    case food
    case places
    case things

    var id: Self { self }

    var localizedTitle: String {
        switch self {
        case .people:
            return String(localized: "People")
        case .feelings:
            return String(localized: "Feelings")
        case .actions:
            return String(localized: "Actions")
        case .food:
            return String(localized: "Food")
        case .places:
            return String(localized: "Places")
        case .things:
            return String(localized: "Things")
        }
    }

    var arabicTitle: String { localizedTitle }

    var systemImage: String {
        switch self {
        case .people:
            return "person.2.fill"
        case .feelings:
            return "heart.fill"
        case .actions:
            return "figure.walk"
        case .food:
            return "fork.knife"
        case .places:
            return "house.fill"
        case .things:
            return "cube.fill"
        }
    }
}
