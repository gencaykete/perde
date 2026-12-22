import Foundation
import PerdeCore

/// Follows the system log to notice when apps start and stop capturing the screen. See `SharingSignal`.
@MainActor
final class SharingWatcher {
    var onChange: ((Set<String>) -> Void)?
    private var process: Process?
    private var input: Pipe?
    private var buffer = Data()
    private var current: Set<String> = []

    func start() {
        guard process == nil else { return }
        let process = Process()
        let pipe = Pipe()
        let input = Pipe()
        // The shell waits for its input to close, which happens however Perde ends, and then stops `log`.
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        process.arguments = ["-c", "/usr/bin/log stream --style compact --predicate \"$1\" </dev/null & read -r _; kill $!", "sh", SharingSignal.predicate]
        process.standardInput = input
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        pipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            if data.isEmpty { handle.readabilityHandler = nil }
            DispatchQueue.main.async { MainActor.assumeIsolated { self?.receive(data) } }
        }
        do {
            try process.run()
            self.process = process
            self.input = input
        } catch {
            NSLog("Perde: screen sharing cannot be detected: \(error)")
        }
    }

    func stop() {
        try? input?.fileHandleForWriting.close()
        input = nil
        process = nil
        buffer = Data()
        current = []
    }

    private func receive(_ data: Data) {
        guard process != nil else { return }
        buffer.append(data)
        while let end = buffer.firstIndex(of: 0x0A) {
            let line = String(decoding: buffer[buffer.startIndex..<end], as: UTF8.self)
            buffer = Data(buffer[buffer.index(after: end)...])
            guard let apps = SharingSignal.capturingApps(in: line), apps != current else { continue }
            current = apps
            onChange?(apps)
        }
    }
}
