import SwiftUI

struct AddWordView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: WordEditorViewModel

    init(repository: BoardRepository) {
        _viewModel = State(initialValue: WordEditorViewModel(repository: repository))
    }

    var body: some View {
        NavigationStack {
            WordEditorForm(viewModel: viewModel)
                .navigationTitle(String(localized: "Add word"))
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
