import AppKit
import Combine
import PerdeCore
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let model = Model()
    private let watcher = SharingWatcher()
    private let offer = OfferPanel()
    private var item: NSStatusItem!
    private var hotKey: HotKey?
    private var settings: NSWindow?
    private var subscriptions: Set<AnyCancellable> = []

    func applicationDidFinishLaunching(_: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let menu = NSMenu()
        menu.delegate = self
        item.menu = menu
        hotKey = HotKey { [weak self] in self?.toggle() }
        model.$isHiding.combineLatest(model.$problem).sink { [weak self] in self?.updateIcon(hiding: $0, problem: $1) }.store(in: &subscriptions)
        watcher.onChange = { [weak self] in self?.sharingChanged($0) }
        model.$offerOnSharing.sink { [weak self] on in on ? self?.watcher.start() : self?.watcher.stop() }.store(in: &subscriptions)
        if !UserDefaults.standard.bool(forKey: "welcomed") {
            UserDefaults.standard.set(true, forKey: "welcomed")
            showSettings()
        }
    }

    /// Opening Perde again is how people look for it when the menu bar has no room for its icon.
    func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        showSettings()
        return false
    }

    func applicationShouldTerminate(_: NSApplication) -> NSApplication.TerminateReply {
        watcher.stop()
        Task {
            await model.finish()
            NSApp.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }

    private func updateIcon(hiding: Bool, problem: String?) {
        let symbol = problem != nil ? "exclamationmark.triangle" : hiding ? "curtains.closed" : "curtains.open"
        let label = problem ?? (hiding ? model.text.hiddenNow : "Perde")
        item.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: label)
        item.button?.toolTip = label
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        if let problem = model.problem { menu.addItem(withTitle: problem, action: nil, keyEquivalent: "") }
        let toggle = menu.addItem(withTitle: model.isHiding ? model.text.bringBack : model.text.hide, action: #selector(toggle), keyEquivalent: "p")
        toggle.keyEquivalentModifierMask = [.control, .option, .command]
        toggle.target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: model.text.settings, action: #selector(showSettings), keyEquivalent: ",").target = self
        menu.addItem(withTitle: model.text.quit, action: #selector(NSApplication.terminate), keyEquivalent: "q")
    }

    @objc private func toggle() {
        offer.close()
        model.toggle()
    }

    private func sharingChanged(_ apps: Set<String>) {
        let text = model.text
        if let id = apps.sorted().first {
            guard !model.isHiding else { return }
            let name = NSRunningApplication.runningApplications(withBundleIdentifier: id).first?.localizedName ?? id
            offer.ask(text.sharing(name), yes: text.hide, no: text.notNow) { [model] in model.hide() }
        } else {
            offer.close()
            guard model.isHiding else { return }
            offer.ask(text.sharingEnded, yes: text.bringBack, no: text.notNow) { [model] in model.bringBack() }
        }
    }

    @objc private func showSettings() {
        if settings == nil {
            let window = NSWindow(contentViewController: NSHostingController(rootView: SettingsView(model: model)))
            window.title = model.text.settingsTitle
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            window.center()
            settings = window
        }
        NSApp.activate()
        settings?.makeKeyAndOrderFront(nil)
    }
}

let app = NSApplication.shared
let delegate = MainActor.assumeIsolated { AppDelegate() }
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
