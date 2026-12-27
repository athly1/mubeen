//
//  VoiceRecorder.swift
//
//
//  Created by Taraf Aldriweesh on 27/12/2026.
//

import AVFoundation
import Observation

/// Records the caregiver saying a word, up to 10 seconds. Created once at launch and shared.
///
/// ```
/// @Environment(VoiceRecorder.self) private var recorder
/// try await recorder.start()   // asks for the microphone the first time
/// recorder.stop()              // or it stops by itself after 10 s
/// recorder.recording           // the m4a data, ready for BoardRepository
/// ```
/// While `isRecording` is true the screen must show a clear sign (App Store rule 2.5.14).
@MainActor
@Observable
final class VoiceRecorder: NSObject {
    enum RecordingError: Error {
        /// The caregiver said no to the microphone. Only the Settings app can change it now.
        case microphoneDenied
        case couldNotStart
    }

    static let maxDuration: TimeInterval = 10

    /// True from `start()` until recording ends for any reason: `stop()`, the 10 s limit, or an interruption.
    private(set) var isRecording = false
    /// The last finished recording, or nil. Cleared when a new one starts.
    private(set) var recording: Data?

    private var recorder: AVAudioRecorder?

    override init() {
        super.init()
        // A phone call or Siri stops the recording; what was said so far is kept.
        NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.stop() }
        }
    }

    func start() async throws {
        guard !isRecording else { return }
        guard await AVAudioApplication.requestRecordPermission() else { throw RecordingError.microphoneDenied }

        let session = AVAudioSession.sharedInstance()
        // .defaultToSpeaker so playing it back afterwards isn't quiet through the earpiece route.
        try session.setCategory(.playAndRecord, options: [.defaultToSpeaker])
        try session.setActive(true)

        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).m4a")
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVSampleRateKey: 44_100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        let recorder = try AVAudioRecorder(url: url, settings: settings)
        recorder.delegate = self
        guard recorder.record(forDuration: Self.maxDuration) else {
            restorePlayback()
            throw RecordingError.couldNotStart
        }
        self.recorder = recorder
        recording = nil
        isRecording = true
    }

    /// Stops early and keeps what was recorded. Does nothing if not recording.
    func stop() {
        guard let recorder else { return }
        recorder.stop()
        finish(ObjectIdentifier(recorder), successfully: true)
    }

    /// Reads the file into `recording`, deletes it, and gives the audio back to the board.
    private func finish(_ finished: ObjectIdentifier, successfully: Bool) {
        // The delegate also calls this after stop(); only the first call counts.
        guard let recorder, ObjectIdentifier(recorder) == finished else { return }
        self.recorder = nil
        isRecording = false
        if successfully { recording = try? Data(contentsOf: recorder.url) }
        try? FileManager.default.removeItem(at: recorder.url)
        restorePlayback()
    }

    /// Back to the board's setting, so words still play in silent mode.
    private func restorePlayback() {
        try? AVAudioSession.sharedInstance().setCategory(.playback)
    }
}

extension VoiceRecorder: AVAudioRecorderDelegate {
    // Called when the 10 s limit is reached, or when the encoder fails.
    nonisolated func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        let finished = ObjectIdentifier(recorder)
        Task { @MainActor in self.finish(finished, successfully: flag) }
    }
}
