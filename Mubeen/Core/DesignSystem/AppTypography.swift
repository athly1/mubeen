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
