import Foundation
import PerdeCore

/// Do Not Disturb has no public API. The Shortcuts app can change it, so Perde runs two shortcuts the user creates.
enum Shortcuts {
    static func areReady() async -> Bool {
        guard let output = await run(["list"]) else { return false }
        let names = Set(output.split(separator: "\n").map(String.init))
        return names.isSuperset(of: [Text.shortcutOn, Text.shortcutOff])
    }

    static func setMuted(_ muted: Bool) async -> Bool {
        await run(["run", muted ? Text.shortcutOn : Text.shortcutOff]) != nil
    }

    /// Standard output, or nil when the command failed or took longer than ten seconds.
    private static func run(_ arguments: [String]) async -> String? {
        await withCheckedContinuation { continuation in
            DispatchQueue.global().async {
                let process = Process()
                let pipe = Pipe()
                process.executableURL = URL(fileURLWithPath: "/usr/bin/shortcuts")
                process.arguments = arguments
                process.standardInput = FileHandle.nullDevice
                process.standardOutput = pipe
                process.standardError = FileHandle.nullDevice
                do { try process.run() } catch { return continuation.resume(returning: nil) }
                let timeout = DispatchWorkItem { process.terminate() }
                DispatchQueue.global().asyncAfter(deadline: .now() + 10, execute: timeout)
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                process.waitUntilExit()
                timeout.cancel()
                continuation.resume(returning: process.terminationStatus == 0 ? String(decoding: data, as: UTF8.self) : nil)
            }
        }
    }
}
