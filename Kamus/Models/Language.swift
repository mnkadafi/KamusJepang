//
//  Language.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//


import Foundation

enum Language: String, CaseIterable {
    case indonesia, english

    var title: String { self == .indonesia ? "Indonesia" : "English" }

    static var saved: Language {
        get { Language(rawValue: UserDefaults.standard.string(forKey: "bahasa") ?? "") ?? .indonesia }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: "bahasa") }
    }
}

extension Notification.Name {
    static let languageChanged = Notification.Name("languageChanged")
}
