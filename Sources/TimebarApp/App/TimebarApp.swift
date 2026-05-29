import SwiftUI

@main
struct TimebarApp: App {
    @StateObject private var store = TimebarStore()

    var body: some Scene {
        MenuBarExtra("Timebar", systemImage: "clock") {
            MenuBarRootView(store: store)
        }
        .menuBarExtraStyle(.window)
    }
}
