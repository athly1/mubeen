//
//  AudioPlayer.swift
//
//
//  Created by Taraf Aldriweesh on 24/12/2026.
//

import AVFoundation
import Observation

/// Speaks words out loud with the bundled child voice clips. Created once at launch and shared through the environment.
///
/// ```
/// @Environment(AudioPlayer.self) private var audio
/// audio.play([word], voice: .boy)
/// ```
/// A word with no clip is skipped (no system voice). A new call stops whatever is playing first.
@MainActor
@Observable
final class AudioPlayer: NSObject {
    private var clipPlayer: AVAudioPlayer?
    private var queue: [BoardWord] = []
    private var voice: ChildVoice = .boy

    override init() {
        super.init()
        // .playback so the board still speaks when the iPad is in silent mode.
        try? AVAudioSession.sharedInstance().setCategory(.playback)
    }

    /// Plays the words in order. Pass one word for a tile tap, or the whole sentence bar.
    func play(_ words: [BoardWord], voice: ChildVoice) {
        stop()
        self.voice = voice
        queue = words
        playNext()
    }

    func stop() {
        queue.removeAll()
        clipPlayer?.stop()
        clipPlayer = nil
    }

    /// The bundled clip for a word, or nil if there isn't one.
    /// A changed text no longer matches the clip, so it gets none.
    static func clipURL(for word: BoardWord, voice: ChildVoice) -> URL? {
        guard !word.hasChangedText else { return nil }
        return Bundle.main.url(forResource: "\(word.id)_\(voice.rawValue)", withExtension: "m4a")
    }

    private func playNext() {
        while !queue.isEmpty {
            let word = queue.removeFirst()
            if let url = Self.clipURL(for: word, voice: voice),
               let player = try? AVAudioPlayer(contentsOf: url) {
                player.delegate = self
                clipPlayer = player
                player.play()
                return
            }
        }
    }
}

extension AudioPlayer: AVAudioPlayerDelegate {
    // Ignores clips that were already stopped by a newer tap.
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        let finished = ObjectIdentifier(player)
        Task { @MainActor in
            if let current = self.clipPlayer, ObjectIdentifier(current) == finished { self.playNext() }
        }
    }
}
