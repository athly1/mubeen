import SwiftUI

struct WordEditorForm: View {
    @Bindable var viewModel: WordEditorViewModel
    @FocusState private var focusedField: Field?

    private enum Field {
        case arabic
        case english
    }

    var body: some View {
        Form {
            Section(String(localized: "Word details")) {
                TextField(String(localized: "Arabic word"), text: $viewModel.form.arabicText)
                    .focused($focusedField, equals: .arabic)
                    .multilineTextAlignment(.trailing)

                TextField(String(localized: "English translation (optional)"), text: $viewModel.form.englishText)
                    .focused($focusedField, equals: .english)
                    .multilineTextAlignment(.leading)
            }

            Section(String(localized: "Image")) {
                ImagePickerView(imageData: $viewModel.form.picture)
            }

            Section(String(localized: "Voice recording (optional)")) {
                WordAudioRecorderView(recordingData: $viewModel.form.recording)
            }

            Section(String(localized: "Category")) {
                Picker(String(localized: "Category"), selection: $viewModel.form.category) {
                    ForEach(WordCategory.allCases) { category in
                        Text(category.localizedTitle).tag(category)
                    }
                }
            }

            if let validationMessage = viewModel.validationMessage {
                Section {
                    Label(validationMessage, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppColors.mist)
        .onSubmit {
            focusedField = focusedField == .arabic ? .english : nil
        }
    }
}
