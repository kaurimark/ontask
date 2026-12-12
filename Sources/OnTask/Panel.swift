import AppKit
import SwiftUI

/// The floating picker. Ctrl+Cmd+T shows it; it closes on Esc, Enter, or a click elsewhere.
@MainActor
final class Panel {
    static let shared = Panel()

    let state = PickerState()
    private let window = KeyPanel()

    private init() {
        let host = NSHostingView(rootView: PickerView(state: state, model: .shared))
        host.sizingOptions = [.preferredContentSize]
        window.contentView = host
    }

    /// Hotkey: hidden -> show picker; shown but not focused (check-in) -> focus; focused -> hide.
    func toggle() {
        if window.isKeyWindow {
            hide()
        } else if window.isVisible {
            window.makeKey()
        } else {
            state.reset(checkIn: false)
            present(focus: true)
        }
    }

    /// At session end. Shown without focus so stray typing in another app cannot restart it.
    func showCheckIn() {
        state.reset(checkIn: true)
        present(focus: false)
    }

    func hide() { window.orderOut(nil) }

    private func present(focus: Bool) {
        window.center()
        if focus { window.makeKeyAndOrderFront(nil) } else { window.orderFrontRegardless() }
    }
}

final class KeyPanel: NSPanel {
    init() {
        super.init(contentRect: NSRect(x: 0, y: 0, width: 380, height: 300),
                   styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        isMovableByWindowBackground = true
        hidesOnDeactivate = false
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    override func resignKey() {
        super.resignKey()
        orderOut(nil)
    }

    // All keys go to the picker; no text field, so nothing else can eat them.
    override func sendEvent(_ event: NSEvent) {
        if event.type == .keyDown, MainActor.assumeIsolated({ Panel.shared.state.handle(event) }) { return }
        super.sendEvent(event)
    }
}

@MainActor @Observable
final class PickerState {
    var input = ""
    /// True until the user types: the next digit replaces the value, like selected text.
    var fresh = true
    var checkIn = false

    var minutes: Int { Int(input) ?? 0 }

    func reset(checkIn: Bool) {
        self.checkIn = checkIn
        input = String(Model.shared.defaultMinutes)
        fresh = true
    }

    func set(_ minutes: Int) {
        input = String(min(600, max(1, minutes)))
        fresh = true
    }

    func start() {
        guard minutes > 0 else { return }
        Model.shared.start(minutes: minutes)
        Panel.shared.hide()
    }

    func stop() {
        Model.shared.stop()
        Panel.shared.hide()
    }

    /// Returns true when the key was used.
    func handle(_ e: NSEvent) -> Bool {
        if e.modifierFlags.contains(.command) {
            if e.charactersIgnoringModifiers == "w" { Panel.shared.hide(); return true }
            return false
        }
        switch e.keyCode {
        case 36, 76: start()                      // Return, keypad Enter
        case 53: Panel.shared.hide()              // Esc
        case 51: fresh = false; input = String(input.dropLast()) // Delete
        case 123: cyclePreset(-1)                 // Left
        case 124: cyclePreset(1)                  // Right
        case 126: set(minutes + 5)                // Up
        case 125: set(minutes - 5)                // Down
        default:
            guard let c = e.charactersIgnoringModifiers?.lowercased(), c.count == 1 else { return false }
            if c == "s", Model.shared.isRunning { stop(); return true }
            guard let d = c.first, d.isASCII, d.isNumber else { return false }
            if fresh { input = ""; fresh = false }
            if input.count < 3 { input.append(d) }
            if input == "0" { input = "" }
        }
        return true
    }

    private func cyclePreset(_ step: Int) {
        let p = Model.presets
        let next = step > 0 ? p.first { $0 > minutes } ?? p[0] : p.last { $0 < minutes } ?? p[p.count - 1]
        set(next)
    }
}
