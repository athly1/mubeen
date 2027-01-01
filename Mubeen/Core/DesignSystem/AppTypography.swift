import SwiftUI

enum AppTypography {

    // MARK: - Display

    static let displayLarge = Font.system(
        size: 34,
        weight: .bold
    )

    static let displayMedium = Font.system(
        size: 28,
        weight: .semibold
    )

    // MARK: - Headings

    static let title = Font.system(
        size: 22,
        weight: .bold
    )

    static let headline = Font.system(
        size: 17,
        weight: .semibold
    )

    // MARK: - Body

    static let body = Font.system(
        size: 17,
        weight: .regular
    )

    static let callout = Font.system(
        size: 16,
        weight: .regular
    )

    static let caption = Font.system(
        size: 12,
        weight: .regular
    )

    // MARK: - Board Tiles

    static let tile = Font.system(
        size: 22,
        weight: .semibold
    )
}

extension Text {
    /// Shows the words in «» or “” in bold, without the marks: "اضغط «أبغى»" → "اضغط **أبغى**".
    /// The texts keep their marks, so translations and the JSON stay plain strings.
    init(boldingQuotes string: String) {
        var result = AttributedString()
        var run = ""
        var isQuoted = false
        func addRun() {
            var part = AttributedString(run)
            if isQuoted { part.inlinePresentationIntent = .stronglyEmphasized }
            result += part
            run = ""
        }
        for character in string {
            switch character {
            case "«", "“":
                addRun()
                isQuoted = true
            case "»", "”":
                addRun()
                isQuoted = false
            default:
                run.append(character)
            }
        }
        addRun()
        self.init(result)
    }
}
