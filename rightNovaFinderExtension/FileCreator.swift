import Cocoa
import os.log

enum FileCreator {

    private static let log = OSLog(subsystem: "com.rightnova.rightNova", category: "FileCreator")

    static func createFile(kind: FileKind, in folder: URL) {
        os_log("createFile kind=%{public}@ folder=%{public}@", log: log, String(describing: kind), folder.path)

        let suggestedName = FileTemplates.defaultName(for: kind)
        let destination = uniqueURL(for: suggestedName, in: folder)
        os_log("Resolved destination: %{public}@", log: log, destination.path)

        do {
            if kind == .folder {
                try FileManager.default.createDirectory(
                    at: destination,
                    withIntermediateDirectories: false,
                    attributes: nil
                )
            } else {
                let body = FileTemplates.contents(for: kind)
                try body.write(to: destination, atomically: true, encoding: .utf8)
                if FileTemplates.shouldBeExecutable(for: kind) {
                    try FileManager.default.setAttributes(
                        [.posixPermissions: 0o755],
                        ofItemAtPath: destination.path
                    )
                }
            }
            os_log("Wrote: %{public}@", log: log, destination.path)
            NSWorkspace.shared.activateFileViewerSelecting([destination])
        } catch {
            os_log("Write failed: %{public}@", log: log, type: .error, error.localizedDescription)
            NSSound.beep()
        }
    }

    private static func uniqueURL(for filename: String, in folder: URL) -> URL {
        let fm = FileManager.default
        var candidate = folder.appendingPathComponent(filename)
        guard fm.fileExists(atPath: candidate.path) else { return candidate }

        let nameOnly = (filename as NSString).deletingPathExtension
        let ext = (filename as NSString).pathExtension

        var index = 2
        while true {
            let suffix = ext.isEmpty ? "\(nameOnly) \(index)" : "\(nameOnly) \(index).\(ext)"
            candidate = folder.appendingPathComponent(suffix)
            if !fm.fileExists(atPath: candidate.path) { return candidate }
            index += 1
        }
    }
}
