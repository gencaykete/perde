import AppKit
import Carbon.HIToolbox

/// A system-wide ⌃⌥⌘P. Unlike event monitors, this needs no Accessibility permission.
@MainActor
final class HotKey {
    private static var action: (() -> Void)?
    private var reference: EventHotKeyRef?

    init(action: @escaping () -> Void) {
        Self.action = action
        var type = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            MainActor.assumeIsolated { HotKey.action?() }
            return noErr
        }, 1, &type, nil, nil)
        let id = EventHotKeyID(signature: 0x50455244, id: 1)
        let status = RegisterEventHotKey(UInt32(kVK_ANSI_P), UInt32(controlKey | optionKey | cmdKey), id, GetApplicationEventTarget(), 0, &reference)
        if status != noErr { NSLog("Perde: the keyboard shortcut is taken (\(status))") }
    }
}
