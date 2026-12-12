import SwiftUI

@main
struct OnTaskApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate
    private let model = Model.shared

    var body: some Scene {
        MenuBarExtra {
            MenuView(model: model)
        } label: {
            MenuLabel(model: model)
        }
        .menuBarExtraStyle(.window)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var hotKey: HotKey?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Ctrl+Cmd+T. Finder uses it for "Add to Sidebar"; a global hotkey wins over app shortcuts.
        hotKey = HotKey(keyCode: HotKey.keyT, modifiers: HotKey.controlCommand) {
            Panel.shared.toggle()
        }
        Model.shared.hotKeyFailed = hotKey?.registered != true
    }
}

struct MenuLabel: View {
    let model: Model

    var body: some View {
        if model.isRunning {
            Text(model.remainingShort).monospacedDigit()
        } else {
            Image(systemName: "circle.dotted")
        }
    }
}
