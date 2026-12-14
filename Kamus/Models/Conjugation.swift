//
//  Conjugation.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//

import Foundation

struct Spelling {
    let text: String
    let kana: String
}

struct Conjugation: Identifiable {
    let id: String
    let plain: Spelling
    let polite: Spelling?
}
