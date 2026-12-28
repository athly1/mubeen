import Foundation
import Observation
#if canImport(AVFoundation)
import AVFoundation
#endif

@MainActor
@Observable
final class WordAudioRecorder {
    var isRecording = false
    var isPlaying = false
    var recordingData: Data?
    var errorMessage: String?

    #if canImport(AVFoundation)
    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private var recordingURL: URL?
    #endif

    init(initialData: Data? = nil) {
        recordingData = initialData
    }

    var hasRecording: Bool {
        recordingData != nil
    }

    func toggleRecording() {
        if isRecording {
            stopRecording()
        } else {
            Task {
                await startRecording()
            }
        }
    }

    func playRecording() {
        guard let recordingData else { return }

        #if canImport(AVFoundation)
        do {
            player?.stop()
            player = try AVAudioPlayer(data: recordingData)
            player?.play()
            isPlaying = true
        } catch {
            errorMessage = String(localized: "Unable to play the recording")
        }
        #endif
    }

    func resetRecording() {
        stopRecording()
        player?.stop()
        player = nil
        recordingData = nil
        isPlaying = false
        errorMessage = nil

        #if canImport(AVFoundation)
        if let recordingURL {
            try? FileManager.default.removeItem(at: recordingURL)
            self.recordingURL = nil
        }
        #endif
    }

    private func startRecording() async {
        #if canImport(AVFoundation)
        let granted = await AVAudioApplication.requestRecordPermission()
        guard granted else {
            errorMessage = String(localized: "Microphone access is required to record audio")
            return
        }

        do {
            try await AudioSession.useRecording()

            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent("mubeen-word-\(UUID().uuidString)")
                .appendingPathExtension("m4a")
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]

            let recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder.prepareToRecord()
            guard recorder.record() else {
                AudioSession.usePlayback()
                errorMessage = String(localized: "Unable to start recording")
                return
            }

            recordingURL = url
            self.recorder = recorder
            isRecording = true
            isPlaying = false
            errorMessage = nil
        } catch {
            AudioSession.usePlayback()
            errorMessage = String(localized: "Unable to start recording")
        }
        #endif
    }

    /// For when the screen closes in the middle of a recording.
    func stopIfRecording() {
        if isRecording { stopRecording() }
    }

    private func stopRecording() {
        #if canImport(AVFoundation)
        guard let recorder else { return }
        recorder.stop()
        recordingData = recordingURL.flatMap { try? Data(contentsOf: $0) }
        self.recorder = nil
        // Gives the audio back to the board, or it would stay silent.
        AudioSession.usePlayback()
        isRecording = false
        isPlaying = false
        #endif
    }
}
