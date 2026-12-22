import AppKit
import PerdeCore
import ServiceManagement

struct ChosenApp: Codable, Identifiable, Hashable {
    let id: String
    let name: String
}

@MainActor
final class Model: ObservableObject {
    private let defaults = UserDefaults.standard
    @Published private(set) var isHiding = false
    @Published private(set) var problem: String?
    @Published private(set) var shortcutsReady = false

    @Published var coverDesktop: Bool { didSet { defaults.set(coverDesktop, forKey: "coverDesktop") } }
    @Published var plainWallpaper: Bool { didSet { defaults.set(plainWallpaper, forKey: "plainWallpaper") } }
    @Published var mute: Bool { didSet { defaults.set(mute, forKey: "mute") } }
    @Published var offerOnSharing: Bool { didSet { defaults.set(offerOnSharing, forKey: "offerOnSharing") } }
    @Published var apps: [ChosenApp] { didSet { defaults.set(try? JSONEncoder().encode(apps), forKey: "apps") } }

    let text = Text()
    private let cover = DesktopCover()
    private let hider = AppHider()
    private var muting: Task<Void, Never>?
    private var didMute = false

    init() {
        defaults.register(defaults: ["coverDesktop": true, "plainWallpaper": true, "mute": true, "offerOnSharing": true])
        coverDesktop = defaults.bool(forKey: "coverDesktop")
        plainWallpaper = defaults.bool(forKey: "plainWallpaper")
        mute = defaults.bool(forKey: "mute")
        offerOnSharing = defaults.bool(forKey: "offerOnSharing")
        apps = defaults.data(forKey: "apps").flatMap { try? JSONDecoder().decode([ChosenApp].self, from: $0) } ?? []
        hider.recover()
    }

    func toggle() { isHiding ? bringBack() : hide() }

    func hide() {
        guard !isHiding else { return }
        isHiding = true
        problem = nil
        if coverDesktop { cover.show(plain: plainWallpaper) }
        hider.begin(chosen: Set(apps.map(\.id)))
        if mute { setMuted(true) }
    }

    func bringBack() {
        guard isHiding else { return }
        isHiding = false
        problem = nil
        cover.hide()
        hider.end()
        if didMute || muting != nil { setMuted(false) }
    }

    /// Runs one after another, so a quick hide and bring back cannot finish in the wrong order.
    private func setMuted(_ muted: Bool) {
        let previous = muting
        muting = Task {
            await previous?.value
            if !muted && !didMute { return }
            let done = await Shortcuts.setMuted(muted)
            if done { didMute = muted }
            if !done && isHiding == muted { problem = muted ? text.muteFailed : text.unmuteFailed }
        }
    }

    /// Called when quitting, so that Do Not Disturb is not left on.
    func finish() async {
        bringBack()
        await muting?.value
    }

    func checkShortcuts() {
        Task { shortcutsReady = await Shortcuts.areReady() }
    }

    var opensAtLogin: Bool {
        get { SMAppService.mainApp.status == .enabled }
        set {
            objectWillChange.send()
            do { newValue ? try SMAppService.mainApp.register() : try SMAppService.mainApp.unregister() }
            catch { NSLog("Perde: login item: \(error)") }
        }
    }

    func addApps(at urls: [URL]) {
        for url in urls {
            guard let id = Bundle(url: url)?.bundleIdentifier, id != Bundle.main.bundleIdentifier, !apps.contains(where: { $0.id == id }) else { continue }
            apps.append(ChosenApp(id: id, name: FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: "")))
        }
    }
}
