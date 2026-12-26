//
//  WordCategory.swift
//
//
//  Created by Taraf Aldriweesh on 23/12/2026.
//

enum WordCategory: String, Codable, CaseIterable, Identifiable {
    // TODO: temp categories to be replaced with Ghada's final list and IDs
    case feelings
    case food
    case places
    case body

    var id: Self { self }
}

