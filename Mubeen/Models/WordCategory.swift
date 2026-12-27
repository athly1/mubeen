//
//  WordCategory.swift
//
//
//  Created by Taraf Aldriweesh on 23/12/2026.
//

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
    static var folders: [WordCategory] { allCases.filter { $0 != .core } }
}
