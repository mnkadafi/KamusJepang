//
//  JapaneseText.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//

import Foundation

func hasKanji(_ text: String) -> Bool {
    text.unicodeScalars.contains { (0x4E00...0x9FFF).contains($0.value) || $0.value == 0x3005 }
}

func isJapanese(_ text: String) -> Bool {
    hasKanji(text) || text.unicodeScalars.contains { (0x3040...0x30FF).contains($0.value) }
}

func romaji(_ kana: String) -> String {
    kana.applyingTransform(.latinToHiragana, reverse: true) ?? ""
}
