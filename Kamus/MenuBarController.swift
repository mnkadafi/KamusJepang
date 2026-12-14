//
//  MenuBarController.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//


import AppKit

final class MenuBarController: NSObject {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

    override init() {
        super.init()
        let icon = NSImage(named: "MenuIcon")
        icon?.size = NSSize(width: 18, height: 18)
        icon?.isTemplate = false
        item.button?.image = icon
        buildMenu()
    }

    private func buildMenu() {
        let menu = NSMenu()
        let header = NSMenuItem(title: "Change Language", action: nil, keyEquivalent: "")
        header.isEnabled = false
        menu.addItem(header)

        for language in Language.allCases {
            let entry = NSMenuItem(title: language.title, action: #selector(choose(_:)), keyEquivalent: "")
            entry.target = self
            entry.representedObject = language.rawValue
            entry.state = language == Language.saved ? .on : .off
            menu.addItem(entry)
        }

        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Exit", action: #selector(NSApplication.terminate(_:)),
                                keyEquivalent: "q"))
        item.menu = menu
    }

    @objc private func choose(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let language = Language(rawValue: raw) else { return }
        Language.saved = language
        buildMenu()
        NotificationCenter.default.post(name: .languageChanged, object: nil)
    }
}
