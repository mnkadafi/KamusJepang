//
//  MenuBarController.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//


import AppKit
import SwiftUI

final class MenuBarController: NSObject {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var shortcutWindow: NSWindow?

    override init() {
        super.init()
        let icon = NSImage(named: "MenuIcon")
        icon?.size = NSSize(width: 18, height: 18)
        icon?.isTemplate = false
        item.button?.image = icon
        buildMenu()
        NotificationCenter.default.addObserver(forName: .shortcutChanged, object: nil, queue: .main) { [weak self] _ in
            self?.buildMenu()
        }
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
        let shortcutItem = NSMenuItem(title: "Shortcut: \(Shortcut.saved.display)",
                                      action: #selector(openShortcut), keyEquivalent: "")
        shortcutItem.target = self
        menu.addItem(shortcutItem)
        menu.addItem(NSMenuItem(title: "Exit", action: #selector(NSApplication.terminate(_:)),
                                keyEquivalent: "q"))
        item.menu = menu
    }
    
    @objc private func openShortcut() {
        if shortcutWindow == nil {
            let window = NSWindow(contentViewController: NSHostingController(rootView: ShortcutView()))
            window.title = "Shortcut"
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            shortcutWindow = window
        }
        NSApp.activate(ignoringOtherApps: true)
        shortcutWindow?.center()
        shortcutWindow?.makeKeyAndOrderFront(nil)
    }

    @objc private func choose(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let language = Language(rawValue: raw) else { return }
        Language.saved = language
        buildMenu()
        NotificationCenter.default.post(name: .languageChanged, object: nil)
    }
}
