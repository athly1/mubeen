import AVFoundation
import SwiftUI

/// Record, play back and clear the caregiver's recording for one word.
/// Recording goes through the shared VoiceRecorder (10 s limit, gives the audio back to the board).
struct WordAudioRecorderView: View {
    @Binding var recordingData: Data?
    @Environment(VoiceRecorder.self) private var recorder
    @State private var player: AVAudioPlayer?
    @State private var errorMessage: String?

    init(recordingData: Binding<Data?>) {
        _recordingData = recordingData
    }

    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            HStack(spacing: AppSpacing.md) {
                AudioRecorderActionButton(
                    systemImage: "arrow.counterclockwise",
                    isEnabled: recordingData != nil && !recorder.isRecording,
                    action: { player?.stop(); recordingData = nil }
                )

                AudioRecorderActionButton(
                    systemImage: "play.fill",
                    isEnabled: recordingData != nil && !recorder.isRecording,
                    action: playRecording
                )

                AudioRecorderActionButton(
                    systemImage: recorder.isRecording ? "stop.fill" : "mic.fill",
                    isEnabled: true,
                    isPrimary: true,
                    action: toggleRecording
                )
            }

            Text(recorder.isRecording ? String(localized: "Recording…") : String(localized: "Record the word in a familiar voice"))
                .font(AppTypography.callout)
                .foregroundStyle(recorder.isRecording ? .red : AppColors.secondaryText)

            if let errorMessage {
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
        // A finished recording (stop, 10 s limit or a call) becomes this word's recording.
        .onChange(of: recorder.isRecording) { _, isRecording in
            if !isRecording, let recording = recorder.recording { recordingData = recording }
        }
        .onDisappear { recorder.stop() }
    }

    private func toggleRecording() {
        if recorder.isRecording {
            recorder.stop()
            return
        }
        player?.stop()
        errorMessage = nil
        Task {
            do {
                try await recorder.start()
            } catch VoiceRecorder.RecordingError.microphoneDenied {
                errorMessage = String(localized: "Microphone access is required to record audio")
            } catch {
                errorMessage = String(localized: "Unable to start recording")
            }
        }
    }

    private func playRecording() {
        guard let recordingData else { return }
        player = try? AVAudioPlayer(data: recordingData)
        if player?.play() != true { errorMessage = String(localized: "Unable to play the recording") }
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
        .environment(VoiceRecorder())
        .padding()
        .background(AppColors.mist)
}
