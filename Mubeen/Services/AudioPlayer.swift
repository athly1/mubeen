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
/// audio.play(["أنا", "أبغى"], voice: .boy)
/// ```
/// A word with no clip is skipped (no system voice). A new call stops whatever is playing first.
@MainActor
@Observable
final class AudioPlayer: NSObject {
    private var clipPlayer: AVAudioPlayer?
    private var queue: [String] = []
    private var voice: ChildVoice = .boy

    /// shortcut: the board shows Arabic text, not word IDs, so clips are found by text here.
    /// Remove when the board reads words from `BoardRepository`. Girl forms (with ة) share the word's ID.
    static let wordIDs: [String: String] = [
        // Main board
        "أنا": "word_i", "أنت": "word_you", "هذا": "word_this", "هنا": "word_here",
        "موية": "word_water", "أبغى": "word_want", "أكثر": "word_more", "ما": "word_not",
        "زيادة": "word_extra", "خلصت": "word_finished", "أكل": "word_food", "ساعدني": "word_help",
        "إيه": "word_yes", "لا": "word_no", "بس": "word_enough", "هذاك": "word_that",
        "تعبان": "word_tired", "يعورني": "word_hurts",
        // People
        "ماما": "word_mom", "بابا": "word_dad", "أخوي": "word_brother", "أختي": "word_sister",
        "جدي": "word_grandpa", "جدتي": "word_grandma", "البيبي": "word_baby", "صديقي": "word_friend",
        "معلمتي": "word_teacher", "دكتور": "word_doctor",
        // Feelings
        "مبسوط": "word_happy", "حزين": "word_sad", "خايف": "word_scared", "زعلان": "word_upset",
        "نعسان": "word_sleepy", "جوعان": "word_hungry", "عطشان": "word_thirsty", "متحمس": "word_excited",
        "مبسوطة": "word_happy", "حزينة": "word_sad", "خايفة": "word_scared", "زعلانة": "word_upset",
        "تعبانة": "word_tired", "نعسانة": "word_sleepy", "جوعانة": "word_hungry",
        "عطشانة": "word_thirsty", "متحمسة": "word_excited",
        // Actions
        "ألعب": "word_play", "أنام": "word_sleep", "آكل": "word_eat", "أشرب": "word_drink",
        "أروح": "word_go", "أقعد": "word_sit", "أوقف": "word_stand", "أسمع": "word_listen",
        "أشوف": "word_see", "أقرا": "word_read", "أرسم": "word_draw", "أفتح": "word_open",
        // Places
        "البيت": "word_home", "المدرسة": "word_school", "الحديقة": "word_park", "الحمام": "word_bathroom",
        "المطبخ": "word_kitchen", "غرفتي": "word_my_room", "المستشفى": "word_hospital",
        "السوق": "word_market", "السيارة": "word_car",
        // Things
        "لعبة": "word_toy", "كورة": "word_ball", "كتاب": "word_book", "قلم": "word_pen",
        "جوال": "word_phone", "شنطة": "word_bag", "كرسي": "word_chair", "ملابس": "word_clothes",
        "جزمة": "word_shoes",
        // Food
        "حليب": "word_milk", "عصير": "word_juice", "خبز": "word_bread", "رز": "word_rice",
        "دجاج": "word_chicken", "تفاح": "word_apple", "موز": "word_banana", "تمر": "word_dates",
        "بيض": "word_eggs", "جبن": "word_cheese", "زبادي": "word_yogurt",
    ]

    override init() {
        super.init()
        // .playback so the board still speaks when the iPad is in silent mode.
        try? AVAudioSession.sharedInstance().setCategory(.playback)
    }

    /// Plays the words in order. Pass one word for a tile tap, or the whole sentence bar.
    func play(_ words: [String], voice: ChildVoice) {
        stop()
        self.voice = voice
        queue = words
        playNext()
    }

    /// Plays the bundled clip for each board word. Custom caregiver recordings
    /// take priority when available, while built-in words use the selected
    /// child voice clips.
    func play(_ words: [BoardWord], voice: ChildVoice) {
        stop()
        self.voice = voice
        playNext(words: words)
    }

    func play(ids: [String], voice: ChildVoice) {
        stop()
        self.voice = voice
        queue = ids
        playNextIDs()
    }

    func stop() {
        queue.removeAll()
        clipPlayer?.stop()
        clipPlayer = nil
    }

    /// The bundled clip for a word, or nil if there isn't one.
    static func clipURL(for word: String, voice: ChildVoice) -> URL? {
        guard let id = wordIDs[word] else { return nil }
        return clipURL(forID: id, voice: voice)
    }

    static func clipURL(forID id: String, voice: ChildVoice) -> URL? {
        Bundle.main.url(forResource: "\(id)_\(voice.rawValue)", withExtension: "m4a")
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

    private func playNext(words: [BoardWord]) {
        guard !words.isEmpty else { return }
        let word = words[0]
        if let recording = word.recording,
           let player = try? AVAudioPlayer(data: recording) {
            player.delegate = self
            clipPlayer = player
            player.play()
            Task { @MainActor in
                while self.clipPlayer === player, player.isPlaying {
                    try? await Task.sleep(for: .milliseconds(100))
                }
                if self.clipPlayer === player {
                    self.playNext(words: Array(words.dropFirst()))
                }
            }
            return
        }

        guard let url = Self.clipURL(forID: word.id, voice: voice),
              let player = try? AVAudioPlayer(contentsOf: url) else {
            playNext(words: Array(words.dropFirst()))
            return
        }
        player.delegate = self
        clipPlayer = player
        player.play()
        Task { @MainActor in
            while self.clipPlayer === player, player.isPlaying {
                try? await Task.sleep(for: .milliseconds(100))
            }
            if self.clipPlayer === player {
                self.playNext(words: Array(words.dropFirst()))
            }
        }
    }

    private func playNextIDs() {
        while !queue.isEmpty {
            let id = queue.removeFirst()
            if let url = Self.clipURL(forID: id, voice: voice),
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
