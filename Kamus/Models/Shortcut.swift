//
//  Shortcut.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 25/12/26.
//


import AppKit
import Carbon.HIToolbox

extension Notification.Name {
    static let shortcutChanged = Notification.Name("shortcutChanged")
}

struct Shortcut: Codable, Equatable {
    var keyCode: UInt32
    var modifiers: UInt32      // format Carbon (cmdKey, optionKey, ...)
    var label: String

    static let standard = Shortcut(keyCode: UInt32(kVK_Space), modifiers: UInt32(cmdKey), label: "Space")

    static var saved: Shortcut {
        get {
            guard let data = UserDefaults.standard.data(forKey: "shortcut"),
                  let value = try? JSONDecoder().decode(Shortcut.self, from: data) else { return .standard }
            return value
        }
        set {
            UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: "shortcut")
            NotificationCenter.default.post(name: .shortcutChanged, object: nil)
        }
    }

    var display: String {
        var text = ""
        if modifiers & UInt32(controlKey) != 0 { text += "⌃" }
        if modifiers & UInt32(optionKey) != 0 { text += "⌥" }
        if modifiers & UInt32(shiftKey) != 0 { text += "⇧" }
        if modifiers & UInt32(cmdKey) != 0 { text += "⌘" }
        return text + label
    }

    static func carbonModifiers(from flags: NSEvent.ModifierFlags) -> UInt32 {
        var result: UInt32 = 0
        if flags.contains(.command) { result |= UInt32(cmdKey) }
        if flags.contains(.option) { result |= UInt32(optionKey) }
        if flags.contains(.control) { result |= UInt32(controlKey) }
        if flags.contains(.shift) { result |= UInt32(shiftKey) }
        return result
    }

    static func label(for event: NSEvent) -> String {
        if Int(event.keyCode) == kVK_Space { return "Space" }
        if let text = event.charactersIgnoringModifiers, text.count == 1,
           let scalar = text.unicodeScalars.first, scalar.value >= 33, scalar.value < 0xF700 {
            return text.uppercased()
        }
        return "Key\(event.keyCode)"
    }
}