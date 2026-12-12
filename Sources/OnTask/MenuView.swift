import ServiceManagement
import SwiftUI

struct MenuView: View {
    @Bindable var model: Model
    @State private var openAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            timer
            history
            Divider()
            settings
            Divider()
            HStack {
                Text("⌃⌘T").foregroundStyle(.secondary)
                Spacer()
                Button("Quit") { NSApp.terminate(nil) }.buttonStyle(.plain).foregroundStyle(.secondary)
            }
            .font(.allo(11))
        }
        .font(.allo(13))
        .padding(16)
        .frame(width: 280)
    }

    private var timer: some View {
        HStack(alignment: .firstTextBaseline) {
            if model.isRunning {
                Text(model.remainingLong)
                    .font(.allo(34, weight: 300))
                Spacer()
                Button("Stop") { model.stop() }
            } else {
                Text("Idle").font(.allo(34, weight: 300)).foregroundStyle(.secondary)
                Spacer()
                Button("Start \(model.defaultMinutes) min") { model.start(minutes: model.defaultMinutes) }
            }
        }
    }

    private var history: some View {
        let days = model.recent(days: 7)
        let top = max(1, days.map(\.count).max() ?? 1)
        return VStack(alignment: .leading, spacing: 8) {
            Text("\(model.today) today").font(.allo(12, weight: 500))
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(days, id: \.date) { day in
                    VStack(spacing: 4) {
                        Text(day.count > 0 ? "\(day.count)" : " ").font(.allo(10)).foregroundStyle(.secondary)
                        Capsule()
                            .fill(Color.primary.opacity(day.count > 0 ? 0.7 : 0.12))
                            .frame(width: 22, height: 4 + 36 * CGFloat(day.count) / CGFloat(top))
                        Text(day.date.formatted(.dateTime.weekday(.narrow)))
                            .font(.allo(10)).foregroundStyle(.tertiary)
                    }
                }
            }
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 8) {
            Stepper("Default \(model.defaultMinutes) min", value: $model.defaultMinutes, in: 5...180, step: 5)
            Toggle("Ding at end", isOn: $model.ding)
            Toggle("Open at login", isOn: $openAtLogin)
                .onChange(of: openAtLogin) { _, on in
                    try? on ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister()
                    openAtLogin = SMAppService.mainApp.status == .enabled
                }
            if model.hotKeyFailed {
                Text("⌃⌘T is taken by another app.").font(.allo(11)).foregroundStyle(.secondary)
            }
        }
        .toggleStyle(.switch)
        .controlSize(.small)
    }
}
