//
//  KamusApp.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//

import SwiftUI
import AppKit
import Carbon.HIToolbox

// MARK: - App

@main
struct KamusApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate
    var body: some Scene { Settings { EmptyView() } }
}

extension Notification.Name {
    static let togglePanel = Notification.Name("togglePanel")
    static let panelShown = Notification.Name("panelShown")
}

final class SearchPanel: NSPanel {
    override var canBecomeKey: Bool { true }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var menuBar: MenuBarController?
    private var panel: SearchPanel!
    private var hotKey: EventHotKeyRef?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)   // tanpa ikon di Dock

        panel = SearchPanel(contentRect: NSRect(x: 0, y: 0, width: 760, height: 640),
                            styleMask: [.borderless, .nonactivatingPanel],
                            backing: .buffered, defer: false)
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.delegate = self
        panel.contentView = NSHostingView(rootView: SearchView())

        NotificationCenter.default.addObserver(self, selector: #selector(toggle),
                                               name: .togglePanel, object: nil)
        menuBar = MenuBarController()
        registerHotKey()
        toggle()
    }

    // Tombol pintas: Option + Spasi.
    // Mau Command + Spasi? Ganti optionKey jadi cmdKey (matikan dulu shortcut Spotlight).
    private func registerHotKey() {
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard),
                                 eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: .togglePanel, object: nil)
            }
            return noErr
        }, 1, &spec, nil, nil)

        RegisterEventHotKey(UInt32(kVK_Space), UInt32(cmdKey),
                            EventHotKeyID(signature: 0x4B4D5553, id: 1),
                            GetApplicationEventTarget(), 0, &hotKey)
    }

    @objc private func toggle() {
        if panel.isVisible {
            panel.orderOut(nil)
            return
        }
        if let screen = NSScreen.main?.visibleFrame {
            panel.setFrameOrigin(NSPoint(x: screen.midX - 380, y: screen.midY - 320))
        }
        panel.makeKeyAndOrderFront(nil)
        NotificationCenter.default.post(name: .panelShown, object: nil)
    }

    func windowDidResignKey(_ notification: Notification) {
        panel.orderOut(nil)
    }
}
