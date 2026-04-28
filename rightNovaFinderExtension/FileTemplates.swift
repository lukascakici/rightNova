import Foundation

enum FileTemplates {

    static func defaultName(for kind: FileKind) -> String {
        switch kind {
        case .emptyFile:         return "untitled"
        case .folder:            return "New Folder"
        case .textDocument:      return "New Text Document.txt"
        case .richTextDocument:  return "New Rich Text Document.rtf"
        case .markdownDocument:  return "New Markdown Document.md"
        case .jsonFile:          return "data.json"
        case .xmlFile:           return "document.xml"
        case .yamlFile:          return "config.yaml"
        case .csvFile:           return "data.csv"
        case .htmlFile:          return "index.html"
        case .cssFile:           return "styles.css"
        case .javascriptFile:    return "script.js"
        case .typescriptFile:    return "script.ts"
        case .pythonFile:        return "main.py"
        case .shellScript:       return "script.sh"
        case .swiftFile:         return "main.swift"
        }
    }

    static func contents(for kind: FileKind) -> String {
        switch kind {
        case .emptyFile, .textDocument, .folder:
            return ""

        case .richTextDocument:
            return #"{\rtf1\ansi\ansicpg1252\cocoartf2761\cocoatextscaling0\cocoaplatform0{\fonttbl\f0\fnil\fcharset0 HelveticaNeue;}{\colortbl;\red255\green255\blue255;}\paperw11900\paperh16840\margl1440\margr1440\vieww11520\viewh8400\viewkind0\pard\f0\fs24 \cf0 }"#

        case .markdownDocument:
            return """
            # Title

            Write your content here.
            """

        case .jsonFile:
            return "{\n}\n"

        case .xmlFile:
            return """
            <?xml version="1.0" encoding="UTF-8"?>
            <root>
            </root>
            """

        case .yamlFile:
            return """
            # YAML configuration
            name: example
            version: 1.0
            """

        case .csvFile:
            return "column1,column2,column3\n"

        case .htmlFile:
            return """
            <!DOCTYPE html>
            <html lang="en">
            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>Document</title>
            </head>
            <body>
            </body>
            </html>
            """

        case .cssFile:
            return """
            :root {
                --primary: #007aff;
            }

            body {
                margin: 0;
                font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
            }
            """

        case .javascriptFile:
            return """
            "use strict";

            function main() {
                console.log("Hello, world!");
            }

            main();
            """

        case .typescriptFile:
            return """
            function main(): void {
                console.log("Hello, world!");
            }

            main();
            """

        case .pythonFile:
            return """
            #!/usr/bin/env python3


            def main() -> None:
                print("Hello, world!")


            if __name__ == "__main__":
                main()
            """

        case .shellScript:
            return """
            #!/usr/bin/env bash
            set -euo pipefail

            echo "Hello, world!"
            """

        case .swiftFile:
            return """
            import Foundation

            print("Hello, world!")
            """
        }
    }

    static func shouldBeExecutable(for kind: FileKind) -> Bool {
        kind == .shellScript
    }
}
