import SwiftUI

struct WordAudioRecorderView: View {
    @Binding var recordingData: Data?
    @State private var recorder: WordAudioRecorder

    init(recordingData: Binding<Data?>) {
        _recordingData = recordingData
        _recorder = State(initialValue: WordAudioRecorder(initialData: recordingData.wrappedValue))
    }

    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            HStack(spacing: AppSpacing.md) {
                AudioRecorderActionButton(
                    systemImage: "arrow.counterclockwise",
                    isEnabled: recorder.hasRecording,
                    action: recorder.resetRecording
                )

                AudioRecorderActionButton(
                    systemImage: "play.fill",
                    isEnabled: recorder.hasRecording,
                    action: recorder.playRecording
                )

                AudioRecorderActionButton(
                    systemImage: recorder.isRecording ? "stop.fill" : "mic.fill",
                    isEnabled: true,
                    isPrimary: true,
                    action: recorder.toggleRecording
                )
            }

            Text(recorder.isRecording ? String(localized: "Recording…") : String(localized: "Record the word in a familiar voice"))
                .font(AppTypography.callout)
                .foregroundStyle(AppColors.secondaryText)

            if let errorMessage = recorder.errorMessage {
                Text(errorMessage)
                    .font(AppTypography.caption)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.md)
        .background(AppColors.white)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.large))
        .onChange(of: recorder.recordingData) { _, newValue in
            recordingData = newValue
        }
        .onDisappear(perform: recorder.stopIfRecording)
    }
}

private struct AudioRecorderActionButton: View {
    let systemImage: String
    let isEnabled: Bool
    var isPrimary = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: isPrimary ? 24 : 18, weight: .semibold))
                .foregroundStyle(isPrimary ? AppColors.white : AppColors.secondaryText)
                .frame(width: isPrimary ? 64 : 48, height: isPrimary ? 64 : 48)
                .background(isPrimary ? AppColors.buttonBlack : AppColors.white)
                .clipShape(Circle())
                .overlay {
                    if !isPrimary {
                        Circle()
                            .stroke(AppColors.line, lineWidth: 1)
                    }
                }
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.4)
        .accessibilityLabel(accessibilityLabel)
    }

    private var accessibilityLabel: String {
        switch systemImage {
        case "mic.fill":
            return String(localized: "Start recording")
        case "stop.fill":
            return String(localized: "Stop recording")
        case "play.fill":
            return String(localized: "Play recording")
        default:
            return String(localized: "Record again")
        }
    }
}

#Preview {
    WordAudioRecorderView(recordingData: .constant(nil))
        .padding()
        .background(AppColors.mist)
}
