import SwiftUI

struct PickerView: View {
    let state: PickerState
    let model: Model

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 4) {
                Text(title).font(.allo(15, weight: 560))
                if let subtitle { Text(subtitle).font(.allo(12)).foregroundStyle(.secondary) }
            }

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(state.input.isEmpty ? "–" : state.input)
                    .font(.allo(76, weight: 250))
                    .contentTransition(.numericText())
                    .padding(.horizontal, 10)
                    .background(state.fresh ? Color.primary.opacity(0.08) : .clear,
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                Text("min").font(.allo(16)).foregroundStyle(.secondary)
            }
            .animation(.snappy(duration: 0.15), value: state.input)

            HStack(spacing: 8) {
                ForEach(Model.presets, id: \.self) { p in
                    Button { state.set(p); state.start() } label: {
                        Text("\(p)")
                            .font(.allo(13, weight: 450))
                            .frame(width: 48, height: 30)
                            .background(Color.primary.opacity(p == state.minutes ? 0.16 : 0.05), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 14) {
                hint("↩", "start")
                hint("← →", "presets")
                if model.isRunning { hint("S", "stop") }
                hint("esc", "close")
            }
        }
        .padding(.vertical, 28)
        .padding(.horizontal, 32)
        .frame(width: 380)
        .glass(cornerRadius: 30)
        .foregroundStyle(.primary)
    }

    private var title: String {
        if state.checkIn { return "Is this the task on the list?" }
        if model.isRunning { return "Running · \(model.remainingLong) left" }
        return "Check in after"
    }

    private var subtitle: String? {
        if state.checkIn { return "If not, switch back. No blame. · \(model.today) today" }
        return nil
    }

    private func hint(_ key: String, _ label: String) -> some View {
        HStack(spacing: 4) {
            Text(key).font(.allo(11, weight: 560))
            Text(label)
        }
        .font(.allo(11))
        .foregroundStyle(.tertiary)
    }
}

extension View {
    /// Liquid Glass on macOS 26 and later, material before it.
    @ViewBuilder
    func glass(cornerRadius: CGFloat) -> some View {
        if #available(macOS 26.0, *) {
            glassEffect(.regular, in: .rect(cornerRadius: cornerRadius))
        } else {
            background(.regularMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        }
    }
}
