import SwiftUI

struct ParentModeToolbar: View {
    let isEditing: Bool
    let speechLevel: ParentSpeechLevel
    let isVoiceSelected: Bool
    let isSpeechLevelSelected: Bool
    let onAddWord: () -> Void
    let onToggleEditing: () -> Void
    let onVoice: () -> Void
    let onSpeechLevel: () -> Void
    let onGuide: () -> Void
    let onExit: () -> Void

    var body: some View {
        VStack(spacing: AppSpacing.xs) {
            ParentModeToolButton(
                title: String(localized: "New word"),
                systemImage: "plus",
                tint: AppColors.warmOrange,
                action: onAddWord
            )
            .tipSpot(.addWord)

            ParentModeToolButton(
                title: isEditing ? String(localized: "Done") : String(localized: "Edit"),
                systemImage: isEditing ? "checkmark" : "pencil",
                tint: AppColors.navyInk,
                action: onToggleEditing
            )
            .tipSpot(.editWord)

            ParentModeToolButton(
                title: String(localized: "Voice preference"),
                systemImage: "speaker.wave.2.fill",
                tint: AppColors.buttonBlack,
                isSelected: isVoiceSelected,
                action: onVoice
            )

            ParentModeToolButton(
                title: String(localized: "Level"),
                subtitle: speechLevel.title,
                systemImage: "chart.bar.fill",
                tint: AppColors.calmBlue,
                isSelected: isSpeechLevelSelected,
                action: onSpeechLevel
            )

            ParentModeToolButton(
                title: String(localized: "Communication guide"),
                systemImage: "questionmark.circle.fill",
                tint: AppColors.blueText,
                action: onGuide
            )
            .tipSpot(.guide)

            ParentModeToolButton(
                title: String(localized: "Exit"),
                systemImage: "rectangle.portrait.and.arrow.right",
                tint: AppColors.buttonBlack,
                action: onExit
            )
        }
        .frame(width: 80)
    }
}

private struct ParentModeToolButton: View {
    let title: String
    var subtitle: String?
    let systemImage: String
    let tint: Color
    let isSelected: Bool
    let action: () -> Void

    init(
        title: String,
        subtitle: String? = nil,
        systemImage: String,
        tint: Color,
        isSelected: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.tint = tint
        self.isSelected = isSelected
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .semibold))
                Text(title)
                    .font(AppTypography.caption)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 10))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .foregroundStyle(tint)
            .frame(width: 72, height: subtitle == nil ? 58 : 68)
            .background(isSelected ? AppColors.calmBlue.opacity(0.16) : AppColors.white)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.medium))
            .overlay {
                RoundedRectangle(cornerRadius: AppRadius.medium)
                    .stroke(isSelected ? AppColors.blueText : AppColors.line, lineWidth: isSelected ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityTitle)
    }

    private var accessibilityTitle: String {
        guard let subtitle else { return title }
        return title + ", " + subtitle
    }
}
