import SwiftUI

struct ModelingInstructionOverlay: View {
    @Environment(\.locale) private var locale
    // The pictures and quoted words follow the child's voice, like the board.
    @AppStorage("childVoice") private var voice: ChildVoice = .boy
    @AppStorage("speechLevel") private var level: ParentSpeechLevel = .oneWord

    let scenario: ModelingScenario
    let categoryGuidance: String?
    /// The parent tapped the scenario's words in order.
    var isComplete = false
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

                if isComplete {
                    // All words tapped: say so, and point to the way back.
                    Label {
                        Text(boldingQuotes: isArabic ? "أحسنت! تقدر تعيد الجملة، أو تضغط «انتهيت»." : "Well done! You can repeat the sentence, or tap “Done”.")
                    } icon: {
                        Image(systemName: "checkmark.circle.fill")
                    }
                        .font(AppTypography.callout)
                        .foregroundStyle(.green)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    Text(boldingQuotes: scenario.instructions(for: locale, voice: voice, level: level))
                        .font(AppTypography.callout)
                        .foregroundStyle(AppColors.navyInk)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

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

            // A labeled button, not a small ✕, so the parent can always see how to leave practice.
            // It fills in once the words are tapped, as the clear next step.
            Button(action: onFinish) {
                Text(isComplete ? (isArabic ? "انتهيت" : "Done") : (isArabic ? "إنهاء" : "End"))
                    .font(AppTypography.callout)
                    .foregroundStyle(isComplete ? AppColors.white : AppColors.navyInk)
                    .padding(.horizontal, AppSpacing.md)
                    .frame(minWidth: 96, minHeight: 44)
                    .background(isComplete ? AppColors.buttonBlack : AppColors.white, in: Capsule())
                    .overlay { Capsule().stroke(AppColors.line, lineWidth: isComplete ? 0 : 1) }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isComplete ? (isArabic ? "انتهيت" : "Done") : (isArabic ? "إنهاء التدريب" : "End practice"))
        }
        .animation(.easeInOut, value: isComplete)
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
