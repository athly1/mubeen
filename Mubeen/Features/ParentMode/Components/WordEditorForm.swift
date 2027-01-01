import SwiftUI

struct WordEditorForm: View {
    @Bindable var viewModel: WordEditorViewModel
    @FocusState private var focusedField: Field?
    @Environment(\.layoutDirection) private var layoutDirection

    private enum Field {
        case arabic
        case english
    }

    var body: some View {
        Form {
            Section {
                // Arabic always sits on the right and English on the left, whatever the app language.
                TextField(String(localized: "Arabic word"), text: $viewModel.form.arabicText)
                    .focused($focusedField, equals: .arabic)
                    .multilineTextAlignment(layoutDirection == .rightToLeft ? .leading : .trailing)

                TextField(String(localized: "English word"), text: $viewModel.form.englishText)
                    .focused($focusedField, equals: .english)
                    .multilineTextAlignment(layoutDirection == .rightToLeft ? .trailing : .leading)

                // Here, next to the fields, so it's seen without scrolling.
                if let validationMessage = viewModel.validationMessage {
                    Label(validationMessage, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                }
            } header: {
                Text(String(localized: "Word details"))
            } footer: {
                Text(String(localized: "Write the word in Arabic, English or both."))
            }

            Section(String(localized: "Image")) {
                ImagePickerView(imageData: $viewModel.form.picture)
            }

            Section(String(localized: "Voice recording (optional)")) {
                WordAudioRecorderView(recordingData: $viewModel.form.recording)
            }

            Section(String(localized: "Category")) {
                Picker(String(localized: "Category"), selection: $viewModel.form.category) {
                    ForEach(viewModel.categories) { category in
                        Text(category.localizedTitle).tag(category)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppColors.mist)
        .onSubmit {
            focusedField = focusedField == .arabic ? .english : nil
        }
        // The "write the word" message goes away as soon as they start typing.
        .onChange(of: viewModel.form.arabicText + viewModel.form.englishText) {
            viewModel.validationMessage = nil
        }
    }
}
