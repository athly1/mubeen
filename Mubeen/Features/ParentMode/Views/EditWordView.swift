import SwiftUI

struct EditWordView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: WordEditorViewModel

    init(repository: BoardRepository, word: BoardWord) {
        _viewModel = State(initialValue: WordEditorViewModel(repository: repository, word: word))
    }

    var body: some View {
        NavigationStack {
            WordEditorForm(viewModel: viewModel)
                .navigationTitle(String(localized: "Edit word"))
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(String(localized: "Cancel")) { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(String(localized: "Save")) {
                            if viewModel.save() { dismiss() }
                        }
                        .fontWeight(.semibold)
                    }
                }
        }
    }
}
