import SwiftUI

struct ModelingInstructionOverlay: View {
    @Environment(\.locale) private var locale
    // The pictures and quoted words follow the child's voice, like the board.
    @AppStorage("childVoice") private var voice: ChildVoice = .boy

    let scenario: ModelingScenario
    let categoryGuidance: String?
    let onFinish: () -> Void

    private var isArabic: Bool {
        locale.identifier.lowercased().hasPrefix("ar")
    }

    private var scenarioImage: ImageResource {
        switch scenario.id {
        case "play_time":
            return voice.illustration(for: "word_excited") ?? .boardApple
        case "reading_time":
            return voice.illustration(for: "word_read") ?? .boardApple
        default:
            return .boardApple
        }
    }

    var body: some View {
        HStack(alignment: .center, spacing: AppSpacing.sm) {
            Button(action: onFinish) {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(AppColors.secondaryText)
                    .frame(width: 32, height: 32)
                    .background(AppColors.white, in: Circle())
                    .frame(width: 44, height: 44)  // a 44 pt tap area around the small circle
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isArabic ? "إنهاء النمذجة" : "End modeling")

            Image(scenarioImage)
                .resizable()
                .scaledToFit()
                .frame(width: 52, height: 52)
                .padding(AppSpacing.xs)
                .background(AppColors.white, in: RoundedRectangle(cornerRadius: AppRadius.medium))

            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(scenario.title(for: locale))
                    .font(AppTypography.headline)
                    .foregroundStyle(AppColors.navyInk)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(scenario.instructions(for: locale, voice: voice))
                    .font(AppTypography.callout)
                    .foregroundStyle(AppColors.navyInk)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack(alignment: .center, spacing: AppSpacing.xs) {
                    Image(systemName: "target")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppColors.warmOrange)

                    Text(isArabic ? "الهدف: " : "Goal: ")
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.blueText)

                    Text(scenario.goal(for: locale))
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if let categoryGuidance {
                    HStack(alignment: .top, spacing: AppSpacing.xs) {
                        Image(systemName: "folder.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(AppColors.warmOrange)

                        Text(categoryGuidance)
                            .font(AppTypography.caption)
                            .foregroundStyle(AppColors.blueText)
                            .multilineTextAlignment(.leading)
                            .lineLimit(2)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .background(AppColors.mist, in: RoundedRectangle(cornerRadius: AppRadius.large))
        .overlay {
            RoundedRectangle(cornerRadius: AppRadius.large)
                .stroke(AppColors.line, lineWidth: 1)
        }
        .shadow(color: AppColors.navyInk.opacity(0.12), radius: 10, y: 4)
        .padding(.horizontal, AppSpacing.md)
        .padding(.top, AppSpacing.sm)
        .environment(\.layoutDirection, isArabic ? .rightToLeft : .leftToRight)
    }
}
