import AppKit
import PerdeCore

/// Hides the chosen apps, and hides them again if they come back while things are hidden.
@MainActor
final class AppHider {
    private static let key = "appsToRestore"
    private var hidden = HiddenApps()
    private var chosen: Set<String> = []
    private var observers: [NSObjectProtocol] = []

    /// Brings back apps left hidden by an earlier run that did not end normally.
    func recover() {
        restore(Set(UserDefaults.standard.stringArray(forKey: Self.key) ?? []))
    }

    func begin(chosen: Set<String>) {
        self.chosen = chosen
        let visible = Set(NSWorkspace.shared.runningApplications.filter { !$0.isHidden }.compactMap(\.bundleIdentifier))
        let hide = hidden.begin(chosen: chosen, visible: visible)
        save()
        running(hide).forEach { $0.hide() }

        let center = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.didUnhideApplicationNotification, NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didActivateApplicationNotification] {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] note in
                guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else { return }
                MainActor.assumeIsolated { self?.appeared(app) }
            })
        }
    }

    func end() {
        observers.forEach(NSWorkspace.shared.notificationCenter.removeObserver)
        observers = []
        restore(hidden.end())
    }

    private func appeared(_ app: NSRunningApplication) {
        guard let id = app.bundleIdentifier, hidden.appeared(id, chosen: chosen) else { return }
        save()
        app.hide()
    }

    private func running(_ ids: Set<String>) -> [NSRunningApplication] {
        NSWorkspace.shared.runningApplications.filter { $0.bundleIdentifier.map(ids.contains) ?? false }
    }

    private func restore(_ ids: Set<String>) {
        running(ids).forEach { $0.unhide() }
        UserDefaults.standard.removeObject(forKey: Self.key)
    }

    private func save() {
        UserDefaults.standard.set(Array(hidden.toRestore), forKey: Self.key)
    }
}
