//
//  WordCategory.swift
//
//
//  Created by Taraf Aldriweesh on 23/12/2026.
//

import Foundation

/// The board's folders, in the order they are shown.
enum WordCategory: String, Codable, CaseIterable, Identifiable {
    case core  // main-board words that belong to no folder (أنا، أبغى…); never offered for added words
    case people
    case feelings
    case actions
    case places
    case things
    case food

    var id: Self { self }

    /// Categories that appear as folders and can hold added words.
    nonisolated static var folders: [WordCategory] { allCases.filter { $0 != .core } }

    /// The name shown in ParentMode, in the app's language.
    var localizedTitle: String {
        switch self {
        case .core: return String(localized: "Main board")
        case .people: return String(localized: "People")
        case .feelings: return String(localized: "Feelings")
        case .actions: return String(localized: "Actions")
        case .places: return String(localized: "Places")
        case .things: return String(localized: "Things")
        // Not just "Food": that's also a word on the main board.
        case .food: return String(localized: "Food & drinks")
        }
    }

    var systemImage: String {
        switch self {
        case .core: return "square.grid.2x2.fill"
        case .people: return "person.2.fill"
        case .feelings: return "heart.fill"
        case .actions: return "figure.walk"
        case .places: return "house.fill"
        case .things: return "cube.fill"
        case .food: return "fork.knife"
        }
    }
}
