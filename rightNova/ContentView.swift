import SwiftUI
import AppKit

struct MenuBarContent: View {
    var body: some View {
        Text("rightNova")
            .font(.system(size: 13, weight: .semibold))

        Divider()

        Button("Extension Settings…") {
            openExtensionSettings()
        }

        Button("About rightNova") {
            openAbout()
        }

        Divider()

        Button("Quit") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }

    private func openExtensionSettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.LoginItems-Settings.extension")
            ?? URL(string: "x-apple.systempreferences:com.apple.preferences.extensions")!
        NSWorkspace.shared.open(url)
    }

    private func openAbout() {
        var options: [NSApplication.AboutPanelOptionKey: Any] = [
            .credits: NSAttributedString(
                string: "Right-click in any Finder folder to create new files instantly.",
                attributes: [.font: NSFont.systemFont(ofSize: 11)]
            ),
            .applicationName: "rightNova",
            .applicationVersion: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        ]
        if let icon = NSImage(named: "AppIcon") {
            options[.applicationIcon] = icon
            NSApplication.shared.applicationIconImage = icon
        }
        NSApplication.shared.orderFrontStandardAboutPanel(options: options)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }
}
