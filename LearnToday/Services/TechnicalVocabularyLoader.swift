//
//  TechnicalVocabularyLoader.swift
//  LearnToday
//
//  Created by Eline Tagsip on 11/16/26.
//

import Foundation

struct TechnicalVocabularyLoader {

    static func load() -> [TechnicalVocabularyTerm] {
        guard let url = Bundle.main.url(
            forResource: "technical_vocabulary",
            withExtension: "json"
        ) else {
            print("technical_vocabulary.json not found")
            return []
        }

        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(
                [TechnicalVocabularyTerm].self,
                from: data
            )
        } catch {
            print("Error loading technical vocabulary: \(error)")
            return []
        }
    }

    /// Picks one term per calendar day, cycling through the whole list,
    /// so the home screen shows a different term each day.
    static func termOfTheDay(
        from terms: [TechnicalVocabularyTerm],
        on date: Date = .now,
        calendar: Calendar = .current
    ) -> TechnicalVocabularyTerm? {
        guard !terms.isEmpty else { return nil }

        // `ordinality(of:in:)` isn't reliable for the .era unit (Apple's docs flag this),
                // so count days from a fixed reference date instead.
                let referenceDate = calendar.date(from: DateComponents(year: 2000, month: 1, day: 1)) ?? date
                let dayNumber = calendar.dateComponents([.day], from: referenceDate, to: date).day ?? 0
        return terms[dayNumber % terms.count]
    }
}
