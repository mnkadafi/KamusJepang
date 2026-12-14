//
//  HistoryService.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//

import Foundation

// Riwayat disimpan di Mac, tetap ada walau aplikasi ditutup
enum HistoryService {
    private static let key = "riwayat"
    private static let limit = 500

    static func load() -> [Word] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let words = try? JSONDecoder().decode([Word].self, from: data) else { return [] }
        return words
    }

    static func save(_ words: [Word]) {
        guard let data = try? JSONEncoder().encode(Array(words.prefix(limit))) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
