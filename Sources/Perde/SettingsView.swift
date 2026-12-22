import AppKit
import PerdeCore
import SwiftUI

struct SettingsView: View {
    @ObservedObject var model: Model
    private var text: PerdeCore.Text { model.text }

    var body: some View {
        Form {
            Section(text.desktopSection) {
                Toggle(text.hideIcons, isOn: $model.coverDesktop)
                Toggle(text.hideWallpaper, isOn: $model.plainWallpaper).disabled(!model.coverDesktop)
            }
            Section(text.appsSection) {
                if model.apps.isEmpty { SwiftUI.Text(text.appsEmpty).foregroundStyle(.secondary) }
                ForEach(model.apps) { app in
                    HStack {
                        Image(nsImage: icon(app)).resizable().frame(width: 20, height: 20).accessibilityHidden(true)
                        SwiftUI.Text(app.name)
                        Spacer()
                        Button { model.apps.removeAll { $0.id == app.id } } label: { Image(systemName: "minus.circle") }
                            .buttonStyle(.borderless)
                            .accessibilityLabel(text.remove(app.name))
                            .help(text.remove(app.name))
                    }
                }
                Button(text.addApp, action: chooseApps)
            }
            Section(text.notificationsSection) {
                Toggle(text.mute, isOn: $model.mute)
                if model.mute {
                    SwiftUI.Text(model.shortcutsReady ? text.muteReady : text.muteSetup)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if !model.shortcutsReady {
                        HStack {
                            Button(text.openShortcuts) { NSWorkspace.shared.open(URL(string: "shortcuts://create-shortcut")!) }
                            Button(text.checkAgain) { model.checkShortcuts() }
                        }
                    }
                }
            }
            Section {
                Toggle(isOn: $model.offerOnSharing) {
                    SwiftUI.Text(text.offer)
                    SwiftUI.Text(text.offerNote)
                }
                Toggle(text.login, isOn: $model.opensAtLogin)
            } header: {
                SwiftUI.Text(text.generalSection)
            } footer: {
                SwiftUI.Text(text.shortcutNote).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 460, height: 700)
        .onAppear { model.checkShortcuts() }
    }

    private func icon(_ app: ChosenApp) -> NSImage {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: app.id) else { return NSImage(named: NSImage.applicationIconName) ?? NSImage() }
        return NSWorkspace.shared.icon(forFile: url.path)
    }

    private func chooseApps() {
        let panel = NSOpenPanel()
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowedContentTypes = [.application]
        panel.allowsMultipleSelection = true
        panel.prompt = text.add
        if panel.runModal() == .OK { model.addApps(at: panel.urls) }
    }
}
