import AppKit
import SwiftUI

/// A small question in the corner. Not a system notification: those may be silenced or shown to the audience.
@MainActor
final class OfferPanel {
    private var panel: NSPanel?

    func ask(_ question: String, yes: String, no: String, action: @escaping () -> Void) {
        close()
        let view = VStack(alignment: .leading, spacing: 12) {
            Text(question).font(.headline).fixedSize(horizontal: false, vertical: true)
            HStack {
                Spacer()
                Button(no) { [weak self] in self?.close() }
                Button(yes) { [weak self] in self?.close(); action() }.buttonStyle(.borderedProminent)
            }
        }.padding(16).frame(width: 340)
        let host = NSHostingView(rootView: view)
        host.setFrameSize(host.fittingSize)
        let panel = NSPanel(contentRect: host.frame, styleMask: [.nonactivatingPanel, .titled, .fullSizeContentView], backing: .buffered, defer: false)
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.sharingType = .none
        panel.isReleasedWhenClosed = false
        panel.contentView = host
        if let area = NSScreen.main?.visibleFrame {
            panel.setFrameOrigin(NSPoint(x: area.maxX - panel.frame.width - 16, y: area.maxY - panel.frame.height - 16))
        }
        panel.orderFrontRegardless()
        self.panel = panel
    }

    func close() {
        panel?.orderOut(nil)
        panel = nil
    }
}
