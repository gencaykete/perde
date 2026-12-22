import Foundation

/// Remembers which apps Perde itself hid, so that apps the user had already hidden stay hidden afterwards.
public struct HiddenApps: Equatable {
    public private(set) var toRestore: Set<String>

    public init(toRestore: Set<String> = []) {
        self.toRestore = toRestore
    }

    /// Returns the apps to hide now.
    public mutating func begin(chosen: Set<String>, visible: Set<String>) -> Set<String> {
        let hide = chosen.intersection(visible)
        toRestore.formUnion(hide)
        return hide
    }

    /// An app was opened or shown while things are hidden. Returns whether to hide it again.
    public mutating func appeared(_ app: String, chosen: Set<String>) -> Bool {
        guard chosen.contains(app) else { return false }
        toRestore.insert(app)
        return true
    }

    public mutating func end() -> Set<String> {
        defer { toRestore = [] }
        return toRestore
    }
}
