import SwiftUI

struct ParentModeGuideView: View {
    @Environment(\.locale) private var locale
    @State private var selectedScenarioID: String?

    let scenarios: [ModelingScenario]
    let onClose: () -> Void
    let onStartModeling: (ModelingScenario) -> Void

    private var isArabic: Bool { locale.identifier.lowercased().hasPrefix("ar") }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xl) {
                GuideHeader(onClose: onClose, isArabic: isArabic)
                CommunicationGuidanceSection(isArabic: isArabic)
                ModelingScenarioSection(
                    scenarios: scenarios,
                    selectedScenarioID: $selectedScenarioID,
                    locale: locale,
                    isArabic: isArabic,
                    onStartModeling: onStartModeling
                )
            }
            .frame(maxWidth: 1120)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, AppSpacing.xl)
            .padding(.vertical, AppSpacing.lg)
        }
        .background(AppColors.white)
        .environment(\.layoutDirection, isArabic ? .rightToLeft : .leftToRight)
    }
}

private struct GuideHeader: View {
    let onClose: () -> Void
    let isArabic: Bool

    var body: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: isArabic ? "chevron.right" : "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(AppColors.blueText)
                    .frame(width: 48, height: 48)
                    .contentShape(Rectangle())  // the whole 48 pt square taps, not just the arrow
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isArabic ? "إغلاق دليل التواصل" : "Close communication guide")

            Spacer()

        }
    }
}

private struct CommunicationGuidanceSection: View {
    let isArabic: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text(isArabic ? "كيف تستخدم اللوحة مع طفلك؟" : "How do you use the board with your child?")
                .font(AppTypography.displayMedium)
                .foregroundStyle(AppColors.navyInk)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(isArabic
                ? "اضغط على رمز الكلمة وأنت تقولها، حتى يرى طفلك كيف يمكن استخدام اللوحة في مواقف الحياة اليومية."
                : "Tap a word symbol while saying it so your child sees how the board can be used in everyday situations.")
                .font(AppTypography.body)
                .foregroundStyle(AppColors.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 0) {
                GuideStep(number: "1", title: isArabic ? "اضغط وأنت تتحدث" : "Tap while you talk", detail: isArabic ? "قل الجملة كاملة واضغط كلمة أو كلمتين منها." : "Say the whole sentence and tap one or two of its words.", isArabic: isArabic)
                    .padding(.vertical, AppSpacing.xs)
                Divider().overlay(AppColors.line)
                GuideStep(number: "2", title: isArabic ? "انتظر" : "Wait", detail: isArabic ? "امنح طفلك وقتًا ليشارك بطريقته دون أن تطلب منه الضغط." : "Give your child time to respond in their own way without asking them to tap.", isArabic: isArabic)
                    .padding(.vertical, AppSpacing.xs)
                Divider().overlay(AppColors.line)
                GuideStep(number: "3", title: isArabic ? "تجاوب مع كل محاولة" : "Respond to every attempt", detail: isArabic ? "إذا أشار طفلك إلى كلمة أو ضغط عليها، فاستجب له." : "If your child points to or taps a word, respond to them.", isArabic: isArabic)
                    .padding(.vertical, AppSpacing.xs)
                Divider().overlay(AppColors.line)
                GuideStep(number: "4", title: isArabic ? "اسأل أسئلة مفتوحة" : "Ask open-ended questions", detail: isArabic ? "اسأل «ماذا تريد؟» بدلًا من سؤال لا يتيح إلا إجابة نعم أو لا." : "Ask “What do you want?” instead of a question that only allows yes or no.", isArabic: isArabic)
                    .padding(.vertical, AppSpacing.xs)
            }
        }
        .padding(AppSpacing.md)
        .background(AppColors.mist, in: RoundedRectangle(cornerRadius: AppRadius.large))
        .overlay {
            RoundedRectangle(cornerRadius: AppRadius.large)
                .stroke(AppColors.line, lineWidth: 1)
        }
    }
}

private struct GuideStep: View {
    let number: String
    let title: String
    let detail: String
    let isArabic: Bool

    var body: some View {
        HStack(alignment: .top, spacing: AppSpacing.sm) {
            Text(number)
                .font(AppTypography.callout)
                .foregroundStyle(AppColors.white)
                .frame(width: 32, height: 32)
                .background(AppColors.warmOrange, in: Circle())

            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(title)
                    .font(AppTypography.headline)
                    .foregroundStyle(AppColors.navyInk)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(detail)
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.secondaryText)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

private struct ModelingScenarioSection: View {
    let scenarios: [ModelingScenario]
    @Binding var selectedScenarioID: String?
    let locale: Locale
    let isArabic: Bool
    let onStartModeling: (ModelingScenario) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text(isArabic ? "اختر موقفًا للتدرب" : "Choose a scenario to practice")
                .font(AppTypography.title)
                .foregroundStyle(AppColors.navyInk)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(isArabic ? "اختر نشاطًا يوميًا، ثم استخدم اللوحة بشكل طبيعي أثناء اتباع الإرشادات." : "Choose an everyday activity, then use the board naturally while following the guidance.")
                .font(AppTypography.body)
                .foregroundStyle(AppColors.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: AppSpacing.md),
                    GridItem(.flexible(), spacing: AppSpacing.md)
                ],
                spacing: AppSpacing.md
            ) {
                ForEach(scenarios) { scenario in
                    ModelingScenarioCard(
                        scenario: scenario,
                        locale: locale,
                        isArabic: isArabic,
                        isSelected: selectedScenarioID == scenario.id,
                        onSelect: { selectedScenarioID = scenario.id },
                        onStart: { onStartModeling(scenario) }
                    )
                }
            }
        }
    }
}

private struct ModelingScenarioCard: View {
    let scenario: ModelingScenario
    let locale: Locale
    let isArabic: Bool
    let isSelected: Bool
    let onSelect: () -> Void
    let onStart: () -> Void
    // The pictures and quoted words follow the child's voice, like the board.
    @AppStorage("childVoice") private var voice: ChildVoice = .boy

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
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Image(scenarioImage)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, minHeight: 132, maxHeight: 160)
                .padding(AppSpacing.sm)
                .background(AppColors.mist, in: RoundedRectangle(cornerRadius: AppRadius.medium))

            Text(scenario.title(for: locale))
                .font(AppTypography.title)
                .foregroundStyle(AppColors.navyInk)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(scenario.description(for: locale))
                .font(AppTypography.body)
                .foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .lineLimit(2)
            ScenarioMetaRow(
                icon: "target",
                label: isArabic ? "الهدف" : "Goal",
                value: scenario.goal(for: locale)
            )
            ScenarioMetaRow(
                icon: "hand.tap",
                label: isArabic ? "ماذا تفعل؟" : "What to do",
                value: scenario.instructions(for: locale, voice: voice)
            )

            Button(action: onStart) {
                Text(isArabic ? "يلا نبدأ" : "Let's start")
                    .font(AppTypography.callout)
                    .foregroundStyle(AppColors.white)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(AppColors.buttonBlack, in: RoundedRectangle(cornerRadius: AppRadius.medium))
            }
            .buttonStyle(.plain)
        }
        .padding(AppSpacing.md)
        .background(AppColors.white, in: RoundedRectangle(cornerRadius: AppRadius.large))
        .overlay {
            RoundedRectangle(cornerRadius: AppRadius.large)
                .stroke(isSelected ? AppColors.blueText : AppColors.line, lineWidth: isSelected ? 2 : 1)
        }
        .contentShape(RoundedRectangle(cornerRadius: AppRadius.large))
        .onTapGesture(perform: onSelect)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct ScenarioMetaRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .top, spacing: AppSpacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(AppColors.warmOrange)
                .frame(width: 32, height: 32)
                .background(AppColors.warmOrange.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(label)
                    .font(AppTypography.callout)
                    .foregroundStyle(AppColors.blueText)
                Text(value)
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.secondaryText)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    ParentModeGuideView(scenarios: ModelingScenarioRepository().scenarios, onClose: {}, onStartModeling: { _ in })
        .frame(width: 1180, height: 760)
}
