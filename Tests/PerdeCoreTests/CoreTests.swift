import Testing
@testable import PerdeCore

@Test func findsAppsCapturingTheScreen() {
    let line = #"2026-12-23 10:00:00 Df ControlCenter[612] [com.apple.controlcenter:sensor-indicators] Active activity attributions changed to ["mic:us.zoom.xos", "scr:us.zoom.xos", "loc:com.google.Chrome"]"#
    #expect(SharingSignal.capturingApps(in: line) == ["us.zoom.xos"])
}

@Test func otherSensorsAreNotSharing() {
    #expect(SharingSignal.capturingApps(in: #"Active activity attributions changed to ["loc:com.google.Chrome"]"#) == [])
    #expect(SharingSignal.capturingApps(in: "Active activity attributions changed to []") == [])
    #expect(SharingSignal.capturingApps(in: #"Recent activity attributions changed to ["scr:a.b"]"#) == nil)
}

@Test func onlyRestoresWhatItHid() {
    var hidden = HiddenApps()
    #expect(hidden.begin(chosen: ["mail", "notes"], visible: ["mail", "safari"]) == ["mail"])
    #expect(hidden.appeared("messages", chosen: ["mail", "notes"]) == false)
    #expect(hidden.appeared("notes", chosen: ["mail", "notes"]) == true)
    #expect(hidden.end() == ["mail", "notes"])
    #expect(hidden.end() == [])
}

@Test func language() {
    #expect(Language.preferred(["tr-TR", "en-US"]) == .tr)
    #expect(Language.preferred(["en-US", "tr-TR"]) == .en)
    #expect(Language.preferred([]) == .en)
}
