//
//  Word.swift
//
//
//  Created by Taraf Aldriweesh on 23/12/2026.
//
/// A built-in word, read from words.json. Its picture and child voice files are named after `id`
struct Word: Codable, Identifiable {
    let id: String
    let arabicText: String
    let englishText: String?
    let category: WordCategory
    let mainBoardPosition: Int?  //nil = not on the main board
    let categoryPosition: Int
}

