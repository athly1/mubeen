import SwiftUI

struct ParentModeGuideView: View {
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            AppColors.mist
                .ignoresSafeArea()

            VStack(spacing: 0) {
                guideHeader

                ScrollView {
                    guideContent
                        .padding(.horizontal, AppSpacing.xl)
                        .padding(.vertical, AppSpacing.lg)
                }
            }
            .background(AppColors.white)
        }
    }

    private var guideHeader: some View {
        HStack {
            Button(action: onContinue) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(AppColors.blueText)
                    .frame(width: 48, height: 48)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(String(localized: "Close communication guide"))

            Spacer()

            Text(String(localized: "Parent Mode — Learn modeling"))
                .font(AppTypography.title)
                .foregroundStyle(AppColors.secondaryText)
        }
        .padding(.horizontal, AppSpacing.lg)
        .frame(height: 64)
        .background(AppColors.white)
    }

    private var guideContent: some View {
        VStack(alignment: .trailing, spacing: AppSpacing.lg) {
            Text(String(localized: "How do you use the board with your child?"))
                .font(AppTypography.displayMedium)
                .foregroundStyle(AppColors.navyInk)
                .frame(maxWidth: .infinity, alignment: .trailing)

            Text(String(localized: "Tap the word picture while saying it, so your child learns how to use the board in everyday situations."))
                .font(AppTypography.body)
                .foregroundStyle(AppColors.secondaryText)
                .frame(maxWidth: .infinity, alignment: .trailing)

            HStack(alignment: .top, spacing: AppSpacing.xl) {
                GuideVideoPlaceholder()
                    .frame(maxWidth: 420)
                    .frame(height: 250)

                VStack(alignment: .trailing, spacing: AppSpacing.md) {
                    GuideStep(
                        number: "1",
                        title: String(localized: "Tap while you talk"),
                        detail: String(localized: "Say the whole sentence and tap one or two of its words")
                    )
                    GuideStep(
                        number: "2",
                        title: String(localized: "Wait"),
                        detail: String(localized: "Give your child time to respond in their own way without asking them to tap")
                    )
                    GuideStep(
                        number: "3",
                        title: String(localized: "Respond to every attempt"),
                        detail: String(localized: "If your child points to or taps a word, respond to them")
                    )
                    GuideStep(
                        number: "4",
                        title: String(localized: "Ask open-ended questions"),
                        detail: String(localized: "Ask “What do you want?” instead of “Do you want water?”")
                    )
                }
                .frame(maxWidth: .infinity)
            }

            GuideTip()
        }
        .frame(maxWidth: 1060)
        .frame(maxWidth: .infinity)
    }
}

private struct GuideVideoPlaceholder: View {
    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            Image(systemName: "play.fill")
                .font(.system(size: 28))
                .foregroundStyle(AppColors.navyInk)
                .frame(width: 56, height: 56)
                .background(AppColors.white)
                .clipShape(Circle())

            Text(String(localized: "Short clip, 20 seconds"))
                .font(AppTypography.callout)
                .foregroundStyle(AppColors.navyInk)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.calmBlue)
        .accessibilityLabel(String(localized: "Short clip, 20 seconds"))
    }
}

private struct GuideStep: View {
    let number: String
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: AppSpacing.sm) {
            VStack(alignment: .trailing, spacing: AppSpacing.xs) {
                Text(title)
                    .font(AppTypography.headline)
                    .foregroundStyle(AppColors.navyInk)
                    .frame(maxWidth: .infinity, alignment: .trailing)

                Text(detail)
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.secondaryText)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }

            Text(number)
                .font(AppTypography.callout)
                .foregroundStyle(AppColors.white)
                .frame(width: 32, height: 32)
                .background(AppColors.navyInk)
                .clipShape(Circle())
        }
    }
}

private struct GuideTip: View {
    var body: some View {
        HStack(spacing: AppSpacing.md) {
            Text(String(localized: "Mealtime"))
                .font(AppTypography.headline)
                .foregroundStyle(AppColors.navyInk)

            Text(String(localized: "Tap “I want”, then “water” while saying “I want water”."))
                .font(AppTypography.body)
                .foregroundStyle(AppColors.secondaryText)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.horizontal, AppSpacing.lg)
        .frame(minHeight: 56)
        .background(AppColors.mist)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.medium))
    }
}

#Preview {
    ParentModeGuideView {}
        .frame(width: 1180, height: 760)
}
