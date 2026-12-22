import AppKit

/// Puts a window over the desktop on every screen: above icons, widgets and wallpaper, below ordinary windows.
/// Nothing on the desktop is changed, so if Perde quits for any reason the desktop is simply visible again.
@MainActor
final class DesktopCover {
    private var windows: [NSWindow] = []
    private var plain = true
    private var observer: NSObjectProtocol?

    func show(plain: Bool) {
        self.plain = plain
        rebuild()
        if observer == nil {
            observer = NotificationCenter.default.addObserver(
                forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
            ) { [weak self] _ in MainActor.assumeIsolated { self?.rebuild() } }
        }
    }

    func hide() {
        if let observer { NotificationCenter.default.removeObserver(observer) }
        observer = nil
        windows.forEach { $0.orderOut(nil) }
        windows = []
    }

    private func rebuild() {
        let old = windows
        windows = NSScreen.screens.map(makeWindow)
        windows.forEach { $0.orderFrontRegardless() }
        old.forEach { $0.orderOut(nil) }
    }

    private func makeWindow(on screen: NSScreen) -> NSWindow {
        let window = NSWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.level = NSWindow.Level(NSWindow.Level.normal.rawValue - 1)
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenNone]
        window.hasShadow = false
        window.animationBehavior = .none
        window.backgroundColor = NSColor(srgbRed: 0.18, green: 0.23, blue: 0.29, alpha: 1)
        window.setFrame(screen.frame, display: false)
        if !plain, let url = NSWorkspace.shared.desktopImageURL(for: screen), let image = NSImage(contentsOf: url) {
            let view = NSView(frame: NSRect(origin: .zero, size: screen.frame.size))
            view.wantsLayer = true
            view.layer?.contents = image
            view.layer?.contentsGravity = .resizeAspectFill
            window.contentView = view
        }
        return window
    }
}
