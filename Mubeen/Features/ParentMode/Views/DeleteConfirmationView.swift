import SwiftUI

struct DeleteConfirmationView: View {
    let word: BoardWord
    let onDelete: () -> Void
    let onReset: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: AppSpacing.md) {
            Image(systemName: word.isAdded ? "trash.fill" : "arrow.counterclockwise")
                .font(.system(size: 40))
                .foregroundStyle(word.isAdded ? .red : AppColors.warmOrange)

            Text(word.isAdded ? String(localized: "Delete word?") : String(localized: "Reset word?"))
                .font(AppTypography.title)
                .foregroundStyle(AppColors.navyInk)

            Text(word.isAdded ? String(localized: "\(word.arabicText) will be deleted from the board.") : String(localized: "\(word.arabicText) will return to its original state."))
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
        .padding(AppSpacing.xl)
        .frame(maxWidth: 460)
        .background(AppColors.white)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.extraLarge))
    }
}
