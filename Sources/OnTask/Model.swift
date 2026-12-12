import AppKit
import Observation

/// One running check-in timer, settings, and the per-day count of completed sessions.
@MainActor @Observable
final class Model {
    static let shared = Model()

    static let presets = [25, 45, 50, 60]

    private(set) var endDate: Date?
    private(set) var now = Date()
    /// Day key "yyyy-MM-dd" (local time) -> completed sessions.
    private(set) var history: [String: Int]
    var hotKeyFailed = false

    var defaultMinutes: Int {
        didSet { defaults.set(defaultMinutes, forKey: "defaultMinutes") }
    }
    var ding: Bool {
        didSet { defaults.set(ding, forKey: "ding") }
    }

    private let defaults = UserDefaults.standard
    private var ticker: Timer?

    private init() {
        let stored = defaults.integer(forKey: "defaultMinutes")
        defaultMinutes = stored > 0 ? stored : 50
        ding = defaults.object(forKey: "ding") as? Bool ?? true
        history = defaults.dictionary(forKey: "history") as? [String: Int] ?? [:]
        // Resume a session that was running when the app quit.
        if let saved = defaults.object(forKey: "endDate") as? Date {
            endDate = saved
            // Async: a session that ended while quit completes after `shared` exists.
            DispatchQueue.main.async { Model.shared.startTicker() }
        }
    }

    var isRunning: Bool { endDate != nil }

    var remaining: TimeInterval { max(0, (endDate ?? now).timeIntervalSince(now)) }

    /// Menu bar text: "42m", or "0:42" in the last minute.
    var remainingShort: String {
        let s = Int(remaining.rounded(.up))
        return s >= 60 ? "\((s + 59) / 60)m" : String(format: "0:%02d", s)
    }

    var remainingLong: String {
        let s = Int(remaining.rounded(.up))
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    var today: Int { history[Self.dayKey(Date())] ?? 0 }

    /// Last `days` days, oldest first.
    func recent(days: Int) -> [(date: Date, count: Int)] {
        let cal = Calendar.current
        let start = cal.startOfDay(for: Date())
        return (0..<days).reversed().compactMap { offset in
            guard let d = cal.date(byAdding: .day, value: -offset, to: start) else { return nil }
            return (d, history[Self.dayKey(d)] ?? 0)
        }
    }

    func start(minutes: Int) {
        guard (1...600).contains(minutes) else { return }
        endDate = Date().addingTimeInterval(TimeInterval(minutes * 60))
        defaults.set(endDate, forKey: "endDate")
        startTicker()
    }

    func stop() {
        endDate = nil
        defaults.removeObject(forKey: "endDate")
        ticker?.invalidate()
        ticker = nil
    }

    private func startTicker() {
        ticker?.invalidate()
        now = Date()
        let t = Timer(timeInterval: 1, repeats: true) { _ in
            MainActor.assumeIsolated { Model.shared.tick() }
        }
        RunLoop.main.add(t, forMode: .common)
        ticker = t
        tick()
    }

    private func tick() {
        now = Date()
        guard let end = endDate, now >= end else { return }
        // Also runs after sleep past the end time: the session still counts.
        stop()
        let key = Self.dayKey(end)
        history[key, default: 0] += 1
        defaults.set(history, forKey: "history")
        if ding { NSSound(named: "Glass")?.play() }
        Panel.shared.showCheckIn()
    }

    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    static func dayKey(_ date: Date) -> String { formatter.string(from: date) }
}
