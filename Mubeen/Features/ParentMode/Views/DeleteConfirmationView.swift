import SwiftUI

struct DeleteConfirmationView: View {
    let word: BoardWord
    let onDelete: () -> Void
    let onReset: () -> Void
    let onCancel: () -> Void
    @Environment(\.locale) private var locale

    // The word as the card shows it in this language.
    private var name: String {
        locale.identifier.lowercased().hasPrefix("ar") ? word.arabicText : word.englishText
    }

    var body: some View {
        VStack(spacing: AppSpacing.md) {
            Image(systemName: word.isAdded ? "trash.fill" : "arrow.counterclockwise")
                .font(.system(size: 40))
                .foregroundStyle(word.isAdded ? .red : AppColors.warmOrange)

            Text(word.isAdded ? String(localized: "Delete word?") : String(localized: "Reset word?"))
                .font(AppTypography.title)
                .foregroundStyle(AppColors.navyInk)

            Text(word.isAdded ? String(localized: "\(name) will be deleted from the board.") : String(localized: "\(name) will return to its original state."))
                .font(AppTypography.body)
                .foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.center)

            HStack(spacing: AppSpacing.sm) {
                Button(String(localized: "Cancel"), action: onCancel)
                    .buttonStyle(.bordered)

                Button(word.isAdded ? String(localized: "Delete") : String(localized: "Reset"), action: word.isAdded ? onDelete : onReset)
                    .buttonStyle(.borderedProminent)
                    .tint(word.isAdded ? .red : AppColors.warmOrange)
            }
        }
        // No card of its own: the sheet is the card, sized to fit (see ParentModeView).
        .padding(AppSpacing.xl)
        .frame(width: 440)
    }
}
