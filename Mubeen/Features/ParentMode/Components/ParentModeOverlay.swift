import SwiftUI

struct ParentModeOverlay: View {
    let title: String
    let message: String
    let dismiss: () -> Void

    var body: some View {
        VStack(alignment: .trailing, spacing: AppSpacing.sm) {
            HStack {
                Spacer()
                Button(action: dismiss) {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.plain)
                .foregroundStyle(AppColors.secondaryText)
                .accessibilityLabel(String(localized: "Close"))
            }

            Text(title)
                .font(AppTypography.headline)
                .foregroundStyle(AppColors.navyInk)

            Text(message)
                .font(AppTypography.callout)
                .foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.trailing)
        }
        .padding(AppSpacing.md)
        .background(AppColors.white)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.extraLarge))
        .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
    }
}

/// التفضيلات: صوت الطفل، ولغة التطبيق.
struct ParentModePreferencesOverlay: View {
    let selectedVoice: ParentVoice?
    let onSelect: (ParentVoice) -> Void
    let onDismiss: () -> Void
    @State private var language = AppLanguage.saved

    var body: some View {
        ParentModeModalContainer(
            title: String(localized: "Preferences"),
            onDismiss: onDismiss
        ) {
            sectionTitle(String(localized: "Voice preference"))

            HStack(spacing: AppSpacing.md) {
                ForEach(ParentVoice.allCases) { voice in
                    ParentModeChoiceCard(
                        voice: voice,
                        title: voice.title,
                        isSelected: voice == selectedVoice,
                        action: { onSelect(voice) }
                    )
                }
            }

            sectionTitle(String(localized: "App language"))
                .padding(.top, AppSpacing.xs)

            HStack(spacing: AppSpacing.md) {
                ForEach(AppLanguage.allCases) { option in
                    languageButton(option)
                }
            }

            // اللغة تتغير لما ينفتح التطبيق من جديد
            if language != AppLanguage.current {
                Text(language.restartMessage)
                    .font(AppTypography.callout)
                    .foregroundStyle(AppColors.navyInk)
                    .multilineTextAlignment(.center)
                    .padding(AppSpacing.sm)
                    .frame(maxWidth: .infinity)
                    .background(AppColors.mist)
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.medium))
            }
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(AppTypography.headline)
            .foregroundStyle(AppColors.navyInk)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }

    private func languageButton(_ option: AppLanguage) -> some View {
        let isSelected = option == language
        return Button {
            option.save()
            language = option
        } label: {
            Text(option.name)
                .font(AppTypography.tile)
                .foregroundStyle(AppColors.navyInk)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(AppColors.white)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.medium))
                .overlay {
                    RoundedRectangle(cornerRadius: AppRadius.medium)
                        .stroke(isSelected ? AppColors.blueText : AppColors.line, lineWidth: isSelected ? 2 : 1)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(option.name)
        .accessibilityValue(isSelected ? String(localized: "Selected") : String(localized: "Not selected"))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct ParentModeSpeechLevelSelectionOverlay: View {
    let selectedLevel: ParentSpeechLevel
    let onSelect: (ParentSpeechLevel) -> Void
    let onDismiss: () -> Void

    var body: some View {
        ParentModeModalContainer(
            title: String(localized: "How many words does the child use at a time?"),
            message: String(localized: "Not using words yet"),
            onDismiss: onDismiss
        ) {
            VStack(spacing: 0) {
                ForEach(ParentSpeechLevel.allCases) { level in
                    Button {
                        onSelect(level)
                    } label: {
                        HStack {
                            Text(level.title)
                                .font(AppTypography.body)
                                .foregroundStyle(AppColors.navyInk)

                            Spacer()

                            if level == selectedLevel {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(AppColors.blueText)
                            }
                        }
                        .padding(.horizontal, AppSpacing.sm)
                        .frame(height: 54)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(level.title)
                    .accessibilityValue(level == selectedLevel ? String(localized: "Selected") : String(localized: "Not selected"))
                    .accessibilityAddTraits(level == selectedLevel ? .isSelected : [])

                    if level != ParentSpeechLevel.allCases.last {
                        Divider()
                    }
                }
            }
            .background(AppColors.white)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.medium))

            Text(String(localized: "Today's tip is about a two-word sentence. Expand your child's message by adding one word."))
                .font(AppTypography.callout)
                .foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(AppSpacing.sm)
                .frame(maxWidth: .infinity)
                .background(AppColors.mist)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.medium))
        }
    }
}

private struct ParentModeModalContainer<Content: View>: View {
    let title: String
    var message: String?
    let onDismiss: () -> Void
    @ViewBuilder let content: () -> Content

    init(
        title: String,
        message: String? = nil,
        onDismiss: @escaping () -> Void,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.message = message
        self.onDismiss = onDismiss
        self.content = content
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.24)
                .ignoresSafeArea()
                .onTapGesture(perform: onDismiss)

            VStack(alignment: .trailing, spacing: AppSpacing.sm) {
                HStack {
                    Button(action: onDismiss) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(AppColors.secondaryText)
                            .frame(width: 32, height: 32)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(String(localized: "Close"))

                    Spacer()
                }

                Text(title)
                    .font(AppTypography.title)
                    .foregroundStyle(AppColors.navyInk)
                    .frame(maxWidth: .infinity, alignment: .center)

                if let message {
                    Text(message)
                        .font(AppTypography.callout)
                        .foregroundStyle(AppColors.secondaryText)
                        .frame(maxWidth: .infinity, alignment: .center)
                }

                content()
            }
            .padding(AppSpacing.lg)
            .frame(maxWidth: 560)
            .background(AppColors.white)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.extraLarge))
            .shadow(color: .black.opacity(0.2), radius: 24, y: 8)
        }
    }
}

#Preview("Preferences") {
    ParentModePreferencesOverlay(
        selectedVoice: .boy,
        onSelect: { _ in },
        onDismiss: {}
    )
    .frame(width: 1024, height: 768)
}

#Preview("Speech level selection") {
    ParentModeSpeechLevelSelectionOverlay(
        selectedLevel: .oneWord,
        onSelect: { _ in },
        onDismiss: {}
    )
    .frame(width: 1024, height: 768)
}

private struct ParentModeChoiceCard: View {
    let voice: ParentVoice
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: AppSpacing.sm) {
                RoundedRectangle(cornerRadius: AppRadius.medium)
                    .stroke(AppColors.calmBlue, style: StrokeStyle(lineWidth: 1, dash: [5]))
                    .frame(height: 112)
                    .overlay {
                        Image(voice.imageName)
                            .resizable()
                            .scaledToFit()
                            .padding(AppSpacing.xs)
                    }

                Text(title)
                    .font(AppTypography.tile)
                    .foregroundStyle(AppColors.navyInk)
            }
            .padding(AppSpacing.sm)
            .frame(maxWidth: .infinity)
            .background(AppColors.white)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.large))
            .overlay {
                RoundedRectangle(cornerRadius: AppRadius.large)
                    .stroke(isSelected ? AppColors.blueText : AppColors.line, lineWidth: isSelected ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityValue(isSelected ? String(localized: "Selected") : String(localized: "Not selected"))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
