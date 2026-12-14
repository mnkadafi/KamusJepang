//
//  EditService.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//

import Foundation

// Arti yang kamu perbaiki sendiri, disimpan di Mac
enum EditService {
    private static let key = "editArti"

    static func load() -> [String: String] {
        UserDefaults.standard.dictionary(forKey: key) as? [String: String] ?? [:]
    }

    static func save(_ edits: [String: String]) {
        UserDefaults.standard.set(edits, forKey: key)
    }
}
