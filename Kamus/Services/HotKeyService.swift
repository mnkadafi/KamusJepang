//
//  HotKeyService.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 25/12/26.
//


import AppKit
import Carbon.HIToolbox

final class HotKeyService {
    static let shared = HotKeyService()
    private var ref: EventHotKeyRef?
    private var handlerInstalled = false

    func register(_ shortcut: Shortcut) {
        unregister()
        installHandler()
        RegisterEventHotKey(shortcut.keyCode, shortcut.modifiers,
                            EventHotKeyID(signature: 0x4B4D5553, id: 1),
                            GetApplicationEventTarget(), 0, &ref)
    }

    func unregister() {
        if let ref { UnregisterEventHotKey(ref) }
        ref = nil
    }

    private func installHandler() {
        guard !handlerInstalled else { return }
        handlerInstalled = true
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard),
                                 eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: .togglePanel, object: nil)
            }
            return noErr
        }, 1, &spec, nil, nil)
    }
}
