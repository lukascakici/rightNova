import SwiftUI

@main
struct rightNovaApp: App {
    var body: some Scene {
        MenuBarExtra {
            MenuBarContent()
        } label: {
            Image(systemName: "sparkles")
        }
    }
}
