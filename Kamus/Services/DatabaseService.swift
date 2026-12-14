//
//  DatabaseService.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//

import Foundation
import SQLite3

final class DatabaseService {
    static let resultLimit = 200
    private var db: OpaquePointer?
    private let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

    var isReady: Bool { db != nil }

    init() {
        guard let path = Bundle.main.path(forResource: "kamus", ofType: "sqlite") else { return }
        if sqlite3_open_v2(path, &db, SQLITE_OPEN_READONLY, nil) != SQLITE_OK { db = nil }
    }

    func search(_ text: String, language: Language) -> [Word] {
        var results: [Word] = []
        var seen = Set<String>()
        func add(_ words: [Word]) {
            results += words.filter { seen.insert($0.slug).inserted }
        }

        let query = text.lowercased()
        if isJapanese(query) {
            add(exact(query, lang: 0))
            add(dictionaryForms(of: query))       // 見ます -> 見る
            add(prefix(query, lang: 0))
        } else {
            let hiragana = query.applyingTransform(.latinToHiragana, reverse: false) ?? ""
            let katakana = query.applyingTransform(.latinToKatakana, reverse: false) ?? ""
            let kana = [hiragana, katakana].filter { isJapanese($0) && $0.allSatisfy { !$0.isASCII } }

            // Kode di database: Indonesia 1-2, Inggris 3-4 (arti utama, arti tambahan)
            let main = language == .indonesia ? 1 : 3
            add(exact(query, lang: main))
            for k in kana { add(exact(k, lang: 0)) }   // romaji
            add(prefix(query, lang: main))
            add(exact(query, lang: main + 1))
            for k in kana { add(prefix(k, lang: 0)) }
        }
        return Array(results.prefix(Self.resultLimit))
    }

    private func exact(_ term: String, lang: Int) -> [Word] {
        fetch("t.term = ?1 AND t.lang = \(lang)", [term])
    }

    private func prefix(_ term: String, lang: Int) -> [Word] {
        fetch("t.term > ?1 AND t.term < ?2 AND t.lang = \(lang)", [term, term + "\u{10FFFF}"])
    }

    // Cari bentuk kamus dari kata yang sudah berubah, lalu pastikan lewat tabel konjugasi
    private func dictionaryForms(of text: String) -> [Word] {
        guard text.count > 1 else { return [] }
        let endings = ["", "る", "う", "く", "ぐ", "す", "つ", "ぬ", "ぶ", "む", "い", "する", "くる", "来る"]
        var found: [Word] = []
        for drop in 1...min(8, text.count - 1) {
            let stem = String(text.dropLast(drop))
            for ending in endings {
                for word in exact(stem + ending, lang: 0) {
                    let form = word.form(for: stem + ending)
                    let base = form?.word ?? form?.reading ?? word.title
                    let rows = conjugate(word: base, reading: form?.reading ?? base, pos: word.partsOfSpeech)
                    let matches = rows.contains { row in
                        [row.plain, row.polite].compactMap { $0 }.contains { $0.text == text || $0.kana == text }
                    }
                    if matches { found.append(word) }
                }
            }
        }
        return found
    }

    private func fetch(_ condition: String, _ values: [String]) -> [Word] {
        let sql = """
            SELECT e.data, e.indo FROM entry e
            WHERE e.id IN (SELECT t.entry_id FROM term t WHERE \(condition))
            ORDER BY e.common DESC, length(e.data) DESC
            LIMIT \(Self.resultLimit)
            """
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { return [] }
        defer { sqlite3_finalize(statement) }
        for (i, value) in values.enumerated() {
            sqlite3_bind_text(statement, Int32(i + 1), value, -1, transient)
        }

        var words: [Word] = []
        let decoder = JSONDecoder()
        while sqlite3_step(statement) == SQLITE_ROW {
            guard let data = sqlite3_column_text(statement, 0),
                  var word = try? decoder.decode(Word.self, from: Data(String(cString: data).utf8))
            else { continue }
            if let indo = sqlite3_column_text(statement, 1) {
                word.indo = try? decoder.decode([String].self, from: Data(String(cString: indo).utf8))
            }
            words.append(word)
        }
        return words
    }
}
