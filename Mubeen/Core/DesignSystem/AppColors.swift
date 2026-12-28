import SwiftUI

enum AppColors {

    // MARK: - Brand Colors

    static let navyInk = Color(hex: 0x1F2544)
    static let white = Color(hex: 0xFFFFFF)
    static let calmBlue = Color(hex: 0x9BB8FF)
    static let pressedBlue = Color(hex: 0x87A0D8)
    static let warmOrange = Color(hex: 0xE68337)
    static let softPink = Color(hex: 0xED98FF)

    // MARK: - Supporting Colors

    static let buttonBlack = Color(hex: 0x1C1C1E)
    static let secondaryText = Color(hex: 0x6B7280)
    static let blueText = Color(hex: 0x3F60A5)
    static let mist = Color(hex: 0xF7F7F7)
    static let line = Color(hex: 0xE5E7EB)
}

// MARK: - Hex Color Initializer

extension Color {

    init(hex: UInt) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}
