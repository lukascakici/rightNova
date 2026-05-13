import Cocoa

enum FileKind: Int, CaseIterable {
    case emptyFile = 1
    case folder
    case textDocument
    case richTextDocument
    case markdownDocument
    case jsonFile
    case xmlFile
    case yamlFile
    case csvFile
    case htmlFile
    case cssFile
    case javascriptFile
    case typescriptFile
    case pythonFile
    case shellScript
    case swiftFile

    var title: String {
        switch self {
        case .emptyFile:         return "Empty File"
        case .folder:            return "Folder"
        case .textDocument:      return "Text Document"
        case .richTextDocument:  return "Rich Text Document"
        case .markdownDocument:  return "Markdown Document"
        case .jsonFile:          return "JSON File"
        case .xmlFile:           return "XML File"
        case .yamlFile:          return "YAML File"
        case .csvFile:           return "CSV File"
        case .htmlFile:          return "HTML File"
        case .cssFile:           return "CSS File"
        case .javascriptFile:    return "JavaScript File"
        case .typescriptFile:    return "TypeScript File"
        case .pythonFile:        return "Python File"
        case .shellScript:       return "Shell Script"
        case .swiftFile:         return "Swift File"
        }
    }

    var iconSymbolName: String {
        switch self {
        case .emptyFile:         return "doc"
        case .folder:            return "folder"
        case .textDocument:      return "doc.text"
        case .richTextDocument:  return "doc.richtext"
        case .markdownDocument:  return "doc.plaintext"
        case .jsonFile, .xmlFile, .yamlFile, .csvFile: return "doc.badge.gearshape"
        case .htmlFile, .cssFile, .javascriptFile, .typescriptFile: return "globe"
        case .pythonFile, .shellScript, .swiftFile: return "chevron.left.forwardslash.chevron.right"
        }
    }
}

enum MenuBuilder {

    static func buildRightNovaMenu() -> NSMenu {
        let root = NSMenu(title: "rightNova")

        let topItem = NSMenuItem(title: "rightNova", action: nil, keyEquivalent: "")
        topItem.image = symbolImage(named: "sparkles")
        let submenu = NSMenu(title: "rightNova")
        topItem.submenu = submenu
        root.addItem(topItem)

        submenu.addItem(makeCategory(title: "Basic", image: "square.grid.2x2"))
        for kind in [FileKind.emptyFile, .folder, .textDocument, .richTextDocument, .markdownDocument] {
            submenu.addItem(makeItem(for: kind))
        }

        submenu.addItem(.separator())
        submenu.addItem(makeCategory(title: "Data", image: "tablecells"))
        for kind in [FileKind.jsonFile, .xmlFile, .yamlFile, .csvFile] {
            submenu.addItem(makeItem(for: kind))
        }

        submenu.addItem(.separator())
        submenu.addItem(makeCategory(title: "Web", image: "globe"))
        for kind in [FileKind.htmlFile, .cssFile, .javascriptFile, .typescriptFile] {
            submenu.addItem(makeItem(for: kind))
        }

        submenu.addItem(.separator())
        submenu.addItem(makeCategory(title: "Code", image: "chevron.left.forwardslash.chevron.right"))
        for kind in [FileKind.pythonFile, .shellScript, .swiftFile] {
            submenu.addItem(makeItem(for: kind))
        }

        submenu.addItem(.separator())
        submenu.addItem(makeCategory(title: "Apps", image: "app"))
        
        let activityMonitorItem = NSMenuItem(
            title: "Activity Monitor",
            action: #selector(FinderSync.openActivityMonitor(_:)),
            keyEquivalent: ""
        )
        activityMonitorItem.image = symbolImage(named: "waveform.path.ecg")
        submenu.addItem(activityMonitorItem)

        return root
    }

    private static func makeItem(for kind: FileKind) -> NSMenuItem {
        let item = NSMenuItem(
            title: kind.title,
            action: #selector(FinderSync.handleNewFile(_:)),
            keyEquivalent: ""
        )
        item.tag = kind.rawValue
        item.image = symbolImage(named: kind.iconSymbolName)
        return item
    }

    private static func makeCategory(title: String, image: String) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.isEnabled = false
        item.image = symbolImage(named: image)
        return item
    }

    private static func symbolImage(named name: String) -> NSImage? {
        if #available(macOS 11.0, *) {
            return NSImage(systemSymbolName: name, accessibilityDescription: nil)
        }
        return nil
    }
}
