import SwiftUI
import WidgetKit

struct ContentView: View {
    @State private var usage: Usage?
    @State private var loading = false

    var body: some View {
        NavigationStack {
            List {
                if let u = usage {
                    Section {
                        Text(Hoshnogo.message(for: u.session?.pct ?? 0))
                            .font(.footnote)
                    }
                    LimitRow(title: "Session", bucket: u.session)
                    LimitRow(title: "7 хоног (бүгд)", bucket: u.week_all)
                    if let m = u.week_model {
                        LimitRow(title: "7 хоног (\(m.label ?? "Model"))", bucket: m)
                    }
                } else {
                    Text(loading ? "Уншиж байна…" : "Өгөгдөл алга, хошного минь 🤷")
                        .font(.footnote)
                }
                Button {
                    Task { await refresh() }
                } label: {
                    Label("Шинэчлэх", systemImage: "arrow.clockwise")
                }
            }
            .navigationTitle("Хошного 🍑")
        }
        .task { await refresh() }
    }

    private func refresh() async {
        loading = true
        if let u = await UsageFetcher.fetch() {
            usage = u
            WidgetCenter.shared.reloadAllTimelines()
        }
        loading = false
    }
}

struct LimitRow: View {
    let title: String
    let bucket: Bucket?

    var body: some View {
        let pct = bucket?.pct ?? 0
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Gauge(value: min(pct, 100), in: 0...100) {
                EmptyView()
            }
            .gaugeStyle(.accessoryLinear)
            .tint(pct >= 90 ? .red : (pct >= 70 ? .orange : .green))
            HStack {
                Text("\(Int(pct.rounded()))%")
                    .font(.headline)
                Spacer()
                if let r = Hoshnogo.resetText(bucket?.resets_at) {
                    Text("↻ \(r)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    ContentView()
}
