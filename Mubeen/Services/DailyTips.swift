//
//  DailyTips.swift
//
//
//  Created by Taraf Aldriweesh on 28/12/2026.
//

import Foundation

/// Picks today's tip for the parent mode card. The date decides, so nothing is saved.
///
/// ```
/// if let tip = DailyTips.today() { Text(tip.text) }
/// ```
/// Each day shows the next tip in tips.json, then it starts again from the first.
enum DailyTips {
    static let all: [DailyTip] = load()

    static func today(_ date: Date = .now, calendar: Calendar = .current) -> DailyTip? {
        // Local days since a fixed start (1 Jan 2001), so the tip changes at the iPad's midnight
        // and tomorrow is always the next one, also across years. (ordinality(of:in: .era) changes at UTC midnight.)
        let start = calendar.startOfDay(for: Date(timeIntervalSinceReferenceDate: 0))
        guard !all.isEmpty,
              let day = calendar.dateComponents([.day], from: start, to: calendar.startOfDay(for: date)).day
        else { return nil }
        // Wraps a wrong clock set before 2001 too.
        return all[(day % all.count + all.count) % all.count]
    }

    /// Reads tips.json from the app bundle.
    private static func load() -> [DailyTip] {
        guard let url = Bundle.main.url(forResource: "tips", withExtension: "json") else {
            assertionFailure("tips.json is missing from the app bundle")
            return []
        }
        do {
            return try JSONDecoder().decode([DailyTip].self, from: Data(contentsOf: url))
        } catch {
            // A typo in tips.json stops the app here while developing, so it's caught before release.
            assertionFailure("tips.json could not be read: \(error)")
            return []
        }
    }
}
