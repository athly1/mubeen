//
//  DailyTip.swift
//
//
//  Created by Taraf Aldriweesh on 28/12/2026.
//

/// One modeling tip for the caregiver, from tips.json. `wordID` is the word that
/// "show me on the board" marks.
struct DailyTip: Codable {
    let text: String
    let wordID: String
}
