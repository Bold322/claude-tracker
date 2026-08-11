import WidgetKit
import SwiftUI

struct UsageEntry: TimelineEntry {
    let date: Date
    let usage: Usage
}

struct UsageProvider: TimelineProvider {
    func placeholder(in context: Context) -> UsageEntry {
        UsageEntry(date: .now, usage: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (UsageEntry) -> Void) {
        if context.isPreview {
            completion(UsageEntry(date: .now, usage: .sample))
            return
        }
        Task {
            completion(UsageEntry(date: .now, usage: await UsageFetcher.fetch() ?? .sample))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<UsageEntry>) -> Void) {
        Task {
            let usage = await UsageFetcher.fetch() ?? .sample
            let entry = UsageEntry(date: .now, usage: usage)
            let next = Date().addingTimeInterval(15 * 60)
            completion(Timeline(entries: [entry], policy: .after(next)))
        }
    }
}

struct HoshnogoWidgetView: View {
    @Environment(\.widgetFamily) private var family
    var entry: UsageEntry

    private var pct: Double { entry.usage.session?.pct ?? 0 }
    private var weekPct: Double { entry.usage.week_all?.pct ?? 0 }
    private var modelPct: Double { entry.usage.week_model?.pct ?? 0 }
    private var modelLabel: String { entry.usage.week_model?.label ?? "Model" }

    var body: some View {
        Group {
            switch family {
            case .accessoryCircular:
                Gauge(value: min(pct, 100), in: 0...100) {
                    Text("🍑")
                } currentValueLabel: {
                    Text("\(Int(pct.rounded()))")
                        .font(.system(.body, design: .rounded, weight: .semibold))
                }
                .gaugeStyle(.accessoryCircular)
                .tint(pct >= 90 ? .red : (pct >= 70 ? .orange : .green))

            case .accessoryCorner:
                Text("🍑")
                    .font(.title3)
                    .widgetLabel {
                        Gauge(value: min(pct, 100), in: 0...100) {
                            Text("\(Int(pct.rounded()))%")
                        }
                        .tint(pct >= 90 ? .red : (pct >= 70 ? .orange : .green))
                    }

            case .accessoryInline:
                Text("🍑 \(Int(pct.rounded()))% · \(modelLabel) \(Int(modelPct.rounded()))%")

            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 2) {
                    Text("🍑 Session \(Int(pct.rounded()))%")
                        .font(.headline)
                    Gauge(value: min(pct, 100), in: 0...100) {
                        EmptyView()
                    }
                    .gaugeStyle(.accessoryLinear)
                    .tint(pct >= 90 ? .red : (pct >= 70 ? .orange : .green))
                    Text("7х \(Int(weekPct.rounded()))% · \(modelLabel) \(Int(modelPct.rounded()))%")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

            default:
                Text("🍑 \(Int(pct.rounded()))%")
            }
        }
        .containerBackground(for: .widget) { Color.clear }
    }
}

struct HoshnogoWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "HoshnogoUsage", provider: UsageProvider()) { entry in
            HoshnogoWidgetView(entry: entry)
        }
        .configurationDisplayName("Хошного 🍑")
        .description("Claude Code session usage")
        .supportedFamilies([.accessoryCircular, .accessoryCorner, .accessoryInline, .accessoryRectangular])
    }
}

@main
struct HoshnogoWidgets: WidgetBundle {
    var body: some Widget {
        HoshnogoWidget()
    }
}
