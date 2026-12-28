import SwiftUI

struct CategoryPickerCard: View {
    let category: WordCategory
    let wordCount: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: AppSpacing.xs) {
                Image(systemName: category.systemImage)
                    .font(.title2)
                Text(category.localizedTitle)
                    .font(AppTypography.headline)
                Text(String(localized: "\(wordCount) words"))
                    .font(AppTypography.caption)
                    .foregroundStyle(isSelected ? AppColors.white.opacity(0.8) : AppColors.secondaryText)
            }
            .foregroundStyle(isSelected ? AppColors.white : AppColors.navyInk)
            .frame(maxWidth: .infinity, minHeight: 104)
            .padding(AppSpacing.sm)
            .background(isSelected ? AppColors.navyInk : AppColors.mist)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.large))
            .overlay {
                RoundedRectangle(cornerRadius: AppRadius.large)
                    .stroke(isSelected ? AppColors.navyInk : AppColors.line, lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(String(localized: "\(category.localizedTitle), \(wordCount) words"))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
