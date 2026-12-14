//
//  Word.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//

import Foundation

struct Word: Codable {
    let slug: String
    let is_common: Bool?
    let jlpt: [String]
    let japanese: [Form]
    var senses: [Sense]
    var indo: [String]?          // arti Indonesia per kelompok, nil kalau belum diterjemahkan

    struct Form: Codable {
        let word: String?
        let reading: String?
    }
    struct Sense: Codable {
        var english_definitions: [String]
        let parts_of_speech: [String]
        let tags: [String]
    }

    func form(for text: String) -> Form? {
        japanese.first { $0.word == text } ?? japanese.first
    }
    var title: String { japanese.first?.word ?? japanese.first?.reading ?? slug }
    var reading: String { japanese.first?.reading ?? title }
    var partsOfSpeech: [String] { senses.flatMap { $0.parts_of_speech } }

    var chips: [String] {
        var list: [String] = []
        if is_common == true { list.append("popular") }
        if let level = jlpt.sorted().last {
            list.append(level.uppercased().replacingOccurrences(of: "-", with: " "))
        }
        let pos = senses.first?.parts_of_speech ?? []
        list += pos.map { $0.components(separatedBy: " (").first ?? $0 }
        if pos.contains(where: { $0.contains("verb") && !$0.contains("Adverb") }) {
            list.append("verb (generic)")
        }
        if senses.first?.tags.contains("Usually written using kana alone") == true {
            list.append("usually kana")
        }
        return list
    }

    // Arti utama: Indonesia kalau sudah diterjemahkan, maksimal 10, tanpa yang dobel
    func meanings(in language: Language) -> String {
        let english = senses.map { $0.english_definitions.joined(separator: "; ") }
        let source = language == .english ? english : (indo ?? english)
        var seen = Set<String>()
        var list: [String] = []
        for line in source {
            for part in line.components(separatedBy: ";") {
                let item = part.trimmingCharacters(in: .whitespaces)
                if !item.isEmpty && seen.insert(item.lowercased()).inserted { list.append(item) }
            }
        }
        return list.prefix(10).joined(separator: "; ")
    }

    var isTranslated: Bool { !(indo ?? []).isEmpty }
}
