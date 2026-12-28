import SwiftUI

struct CategorySelectionView: View {
    @Environment(\.dismiss) private var dismiss
    let selectedCategory: WordCategory
    let onSelect: (WordCategory) -> Void

    var body: some View {
        NavigationStack {
            List(WordCategory.allCases) { category in
                Button {
                    onSelect(category)
                    dismiss()
                } label: {
                    HStack {
                        Label(category.localizedTitle, systemImage: category.systemImage)
                        Spacer()
                        if category == selectedCategory {
                            Image(systemName: "checkmark")
                                .foregroundStyle(AppColors.blueText)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .navigationTitle(String(localized: "Choose category"))
        }
    }
}
