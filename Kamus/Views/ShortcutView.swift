//
//  ShortcutView.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 25/12/26.
//


import SwiftUI
import AppKit
import Carbon.HIToolbox

struct ShortcutView: View {
    @State private var shortcut = Shortcut.saved
    @State private var recording = false
    @State private var monitor: Any?
    @State private var message = ""

    var body: some View {
        VStack(spacing: 14) {
            Text("Shortcut buka kamus").font(.headline)

            Button { recording ? stop() : start() } label: {
                Text(recording ? "Tekan kombinasi tombol..." : shortcut.display)
                    .frame(width: 220, height: 30)
            }

            Text(message).font(.caption).foregroundStyle(.secondary)
                .frame(height: 30)

            HStack {
                Button("Reset ke ⌘ Space") {
                    stop()
                    Shortcut.saved = .standard
                    HotKeyService.shared.register(.standard)
                    shortcut = .standard
                    message = "Dikembalikan ke ⌘ Space."
                }
                Button("Selesai") { NSApp.keyWindow?.close() }
            }
        }
        .padding(24)
        .frame(width: 340)
        .onDisappear { stop() }
    }

    private func start() {
        recording = true
        message = "Esc untuk batal"
        HotKeyService.shared.unregister()     // supaya shortcut lama tidak ikut terpicu

        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if Int(event.keyCode) == kVK_Escape {
                message = ""
                stop()
                return nil
            }
            let modifiers = Shortcut.carbonModifiers(from: event.modifierFlags)
            guard modifiers != 0 else {
                message = "Pakai minimal satu tombol ⌘ ⌥ ⌃ atau ⇧."
                return nil
            }
            let new = Shortcut(keyCode: UInt32(event.keyCode), modifiers: modifiers,
                               label: Shortcut.label(for: event))
            Shortcut.saved = new
            shortcut = new
            message = "Tersimpan: \(new.display)"
            stop()
            return nil
        }
    }

    private func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        recording = false
        HotKeyService.shared.register(Shortcut.saved)
    }
}
