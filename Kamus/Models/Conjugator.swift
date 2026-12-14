//
//  Conjugator.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//

import Foundation

private let verbNames = ["Present", "Negative", "Past", "Past negative", "Te form", "Tai form",
                         "Volitional", "Imperative", "Passive", "Conditional",
                         "Provisional conditional", "Causative", "Potential"]

private func table(_ names: [String], _ plain: [String], _ polite: [String],
                   _ make: (String) -> Spelling) -> [Conjugation] {
    names.indices.map { i in
        Conjugation(id: names[i], plain: make(plain[i]),
                    polite: i < polite.count ? make(polite[i]) : nil)
    }
}

private func politeForms(stem s: String, te: String, passive: String) -> [String] {
    [s + "ます", s + "ません", s + "ました", s + "ませんでした", s + "まして", s + "たいです",
     s + "ましょう", te + "ください", String(passive.dropLast()) + "ます"]
}

func conjugate(word: String, reading: String, pos: [String]) -> [Conjugation] {
    func has(_ key: String) -> Bool { pos.contains { $0.contains(key) } }

    // Tambahkan akhiran ke batang kata versi kanji dan versi kana
    func joiner(_ textStem: String, _ kanaStem: String) -> (String) -> Spelling {
        { Spelling(text: textStem + $0, kana: kanaStem + $0) }
    }

    if has("Kuru verb") {
        let plain = ["くる", "こない", "きた", "こなかった", "きて", "きたい", "こよう", "こい",
                     "こられる", "きたら", "くれば", "こさせる", "こられる"]
        let textStem = String(word.dropLast(2))
        let kanaStem = String(reading.dropLast(2))
        let kanji = word.hasSuffix("来る")
        return table(verbNames, plain, politeForms(stem: "き", te: "きて", passive: "こられる")) { tail in
            Spelling(text: textStem + (kanji ? "来" + String(tail.dropFirst()) : tail),
                     kana: kanaStem + tail)
        }
    }

    if has("Ichidan verb") {
        let plain = ["る", "ない", "た", "なかった", "て", "たい", "よう", "ろ",
                     "られる", "たら", "れば", "させる", "られる"]
        return table(verbNames, plain, politeForms(stem: "", te: "て", passive: "られる"),
                     joiner(String(word.dropLast()), String(reading.dropLast())))
    }

    if has("Godan verb"), let last = reading.last {
        let rows: [Character: [String]] = [
            "う": ["わ", "い", "え", "お", "って", "った"],
            "く": ["か", "き", "け", "こ", "いて", "いた"],
            "ぐ": ["が", "ぎ", "げ", "ご", "いで", "いだ"],
            "す": ["さ", "し", "せ", "そ", "して", "した"],
            "つ": ["た", "ち", "て", "と", "って", "った"],
            "ぬ": ["な", "に", "ね", "の", "んで", "んだ"],
            "ぶ": ["ば", "び", "べ", "ぼ", "んで", "んだ"],
            "む": ["ま", "み", "め", "も", "んで", "んだ"],
            "る": ["ら", "り", "れ", "ろ", "って", "った"]
        ]
        guard var r = rows[last] else { return [] }
        if has("Iku/Yuku") { r[4] = "って"; r[5] = "った" }
        var i = r[1]
        var imperative = r[2]
        if has("-aru special") { i = "い"; imperative = "い" }
        let (a, e, o, te, ta) = (r[0], r[2], r[3], r[4], r[5])

        let plain = [String(last), a + "ない", ta, a + "なかった", te, r[1] + "たい", o + "う",
                     imperative, a + "れる", ta + "ら", e + "ば", a + "せる", e + "る"]
        var result = table(verbNames, plain, politeForms(stem: i, te: te, passive: a + "れる"),
                           joiner(String(word.dropLast()), String(reading.dropLast())))

        // ある: bentuk negatifnya ない
        if reading == "ある" {
            let negative = table(["Negative", "Past negative"], ["ない", "なかった"],
                                 ["ありません", "ありませんでした"], joiner("", ""))
            result = result
                .filter { !["Passive", "Causative", "Potential"].contains($0.id) }
                .map { row in negative.first { $0.id == row.id } ?? row }
        }
        return result
    }

    if has("Suru verb") {
        let plain = ["する", "しない", "した", "しなかった", "して", "したい", "しよう", "しろ",
                     "される", "したら", "すれば", "させる", "できる"]
        let textStem = word.hasSuffix("する") ? String(word.dropLast(2)) : word
        let kanaStem = reading.hasSuffix("する") ? String(reading.dropLast(2)) : reading
        return table(verbNames, plain, politeForms(stem: "し", te: "して", passive: "される"),
                     joiner(textStem, kanaStem))
    }

    if has("I-adjective") {
        var textStem = String(word.dropLast())
        var kanaStem = String(reading.dropLast())
        // いい → よくない, かっこいい → かっこよくない
        if reading.hasSuffix("いい") {
            kanaStem = String(reading.dropLast(2)) + "よ"
            if word.hasSuffix("いい") { textStem = String(word.dropLast(2)) + "よ" }
        }
        let names = ["Present", "Negative", "Past", "Past negative", "Te form",
                     "Conditional", "Provisional conditional", "Adverb"]
        let plain = ["い", "くない", "かった", "くなかった", "くて", "かったら", "ければ", "く"]
        let polite = ["いです", "くないです", "かったです", "くなかったです"]
        var result = table(names, plain, polite, joiner(textStem, kanaStem))
        result[0] = Conjugation(id: "Present", plain: Spelling(text: word, kana: reading),
                                polite: Spelling(text: word + "です", kana: reading + "です"))
        return result
    }

    if has("Na-adjective") {
        let names = ["Present", "Negative", "Past", "Past negative", "Te form",
                     "Conditional", "Sebelum kata benda", "Adverb"]
        let plain = ["だ", "じゃない", "だった", "じゃなかった", "で", "なら", "な", "に"]
        let polite = ["です", "じゃありません", "でした", "じゃありませんでした"]
        return table(names, plain, polite, joiner(word, reading))
    }

    return []
}
