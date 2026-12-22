import Foundation

/// Reads the lines macOS logs for its own privacy indicator, such as
/// `Active activity attributions changed to ["scr:us.zoom.xos", "mic:us.zoom.xos"]`.
/// There is no public API for this, so the format may change between macOS versions.
public enum SharingSignal {
    public static let predicate = """
    subsystem == "com.apple.controlcenter" AND category == "sensor-indicators" \
    AND eventMessage BEGINSWITH "Active activity attributions changed to"
    """

    /// Bundle identifiers capturing the screen, or nil when the line says nothing about it.
    public static func capturingApps(in line: String) -> Set<String>? {
        guard let marker = line.range(of: "Active activity attributions changed to [") else { return nil }
        let entries = line[marker.upperBound...].matches(of: #/"([A-Za-z]+):([^"]+)"/#)
        return Set(entries.filter { $0.1.lowercased().hasPrefix("scr") }.map { String($0.2) })
    }
}
