import Cocoa
import FinderSync
import os.log

class FinderSync: FIFinderSync {

    private let log = OSLog(subsystem: "com.rightnova.rightNova", category: "FinderSync")

    override init() {
        super.init()

        FIFinderSyncController.default().directoryURLs = [
            URL(fileURLWithPath: NSHomeDirectory()),
            URL(fileURLWithPath: "/Volumes"),
            URL(fileURLWithPath: "/Users")
        ]

        os_log("FinderSync init — monitoring %{public}@",
               log: log,
               FIFinderSyncController.default().directoryURLs?.map { $0.path }.joined(separator: ", ") ?? "<nil>")
    }

    override func beginObservingDirectory(at url: URL) {}
    override func endObservingDirectory(at url: URL) {}
    override func requestBadgeIdentifier(for url: URL) {}

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        os_log("menu(for:) called kind=%d", log: log, menuKind.rawValue)
        guard menuKind == .contextualMenuForContainer || menuKind == .contextualMenuForItems else {
            return nil
        }
        return MenuBuilder.buildRightNovaMenu()
    }

    func targetFolderURL() -> URL? {
        let controller = FIFinderSyncController.default()

        if let targeted = controller.targetedURL() {
            var isDir: ObjCBool = false
            if FileManager.default.fileExists(atPath: targeted.path, isDirectory: &isDir), isDir.boolValue {
                return targeted
            }
            return targeted.deletingLastPathComponent()
        }

        if let selected = controller.selectedItemURLs(), let first = selected.first {
            var isDir: ObjCBool = false
            if FileManager.default.fileExists(atPath: first.path, isDirectory: &isDir), isDir.boolValue {
                return first
            }
            return first.deletingLastPathComponent()
        }

        return nil
    }

    @objc func handleNewFile(_ sender: NSMenuItem) {
        os_log("handleNewFile fired: %{public}@ tag=%d", log: log, sender.title, sender.tag)

        guard let kind = FileKind(rawValue: sender.tag) else {
            os_log("Unknown tag %d", log: log, type: .error, sender.tag)
            NSSound.beep()
            return
        }
        guard let folder = targetFolderURL() else {
            os_log("Could not resolve target folder", log: log, type: .error)
            NSSound.beep()
            return
        }
        os_log("Creating kind=%{public}@ in %{public}@", log: log, String(describing: kind), folder.path)
        FileCreator.createFile(kind: kind, in: folder)
    }

    @objc func openActivityMonitor(_ sender: NSMenuItem) {
        os_log("openActivityMonitor fired", log: log)
        if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.ActivityMonitor") {
            let configuration = NSWorkspace.OpenConfiguration()
            NSWorkspace.shared.openApplication(at: url, configuration: configuration, completionHandler: { (app, error) in
                if let error = error {
                    os_log("Failed to open Activity Monitor: %{public}@", log: self.log, type: .error, error.localizedDescription)
                }
            })
        } else {
            os_log("Could not find Activity Monitor", log: log, type: .error)
            NSSound.beep()
        }
    }
}
