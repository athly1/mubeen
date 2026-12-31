//
//  AudioSession.swift
//
//
//  Created by Taraf Aldriweesh on 28/12/2026.
//

import AVFoundation
import os

/// Switches the app's audio between playing (the board) and recording (ParentMode).
/// AVAudioSession calls can block for a moment, so they run off the main thread to keep taps instant.
nonisolated enum AudioSession {
    private static let log = Logger(subsystem: "com.betheimpact.mubeen", category: "audio")

    /// The board's setting: plays even when the iPad is in silent mode.
    /// A failure is logged, not shown: the board still plays, just not in silent mode.
    static func usePlayback() {
        Task.detached {
            do {
                try AVAudioSession.sharedInstance().setCategory(.playback)
            } catch {
                log.error("Could not set the playback category: \(error)")
            }
        }
    }

    /// Turns the microphone on. Throws so the recording screen can show the error.
    static func useRecording() async throws {
        try await Task.detached {
            let session = AVAudioSession.sharedInstance()
            // .defaultToSpeaker so the recording isn't played back quietly through the earpiece route.
            try session.setCategory(.playAndRecord, options: [.defaultToSpeaker])
            try session.setActive(true)
        }.value
    }
}
