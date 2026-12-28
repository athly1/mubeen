import Foundation
import Observation

@MainActor
@Observable
final class CategorySelectionViewModel {
    let categories: [WordCategory]
    var selectedCategory: WordCategory?

    init(categories: [WordCategory] = WordCategory.allCases, selectedCategory: WordCategory? = nil) {
        self.categories = categories
        self.selectedCategory = selectedCategory
    }

    func select(_ category: WordCategory) {
        selectedCategory = category
    }
}
