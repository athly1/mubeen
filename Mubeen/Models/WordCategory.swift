import Foundation

enum WordCategory: String, Codable, CaseIterable, Identifiable {
    case feelings
    case food
    case places
    case body

    var id: Self { self }

    var localizedTitle: String {
        switch self {
        case .feelings:
            return String(localized: "Feelings")
        case .food:
            return String(localized: "Food")
        case .places:
            return String(localized: "Places")
        case .body:
            return String(localized: "Body")
        }
    }

    var arabicTitle: String { localizedTitle }

    var systemImage: String {
        switch self {
        case .feelings:
            return "heart.fill"
        case .food:
            return "fork.knife"
        case .places:
            return "house.fill"
        case .body:
            return "figure.stand"
        }
    }
}
