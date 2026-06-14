import SwiftUI
import WidgetKit

private enum WidgetConstants {
    static let kind = "AlwaysVisibleTodosWidget"
}

struct TodoEntry: TimelineEntry {
    let date: Date
    let snapshot: TodoSnapshot
}

struct TodoProvider: TimelineProvider {
    func placeholder(in context: Context) -> TodoEntry {
        TodoEntry(date: Date(), snapshot: .preview)
    }

    func getSnapshot(in context: Context, completion: @escaping (TodoEntry) -> Void) {
        let snapshot = context.isPreview ? .preview : TodoSharedStorage.loadSnapshot()
        completion(TodoEntry(date: Date(), snapshot: snapshot))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TodoEntry>) -> Void) {
        let entry = TodoEntry(date: Date(), snapshot: TodoSharedStorage.loadSnapshot())
        completion(Timeline(entries: [entry], policy: .never))
    }
}

struct AlwaysVisibleTodosWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family

    let entry: TodoEntry

    var body: some View {
        switch family {
        case .accessoryCircular:
            CircularLockScreenView(snapshot: entry.snapshot)
        case .accessoryInline:
            Text(entry.snapshot.inlineSummary)
        case .accessoryRectangular:
            RectangularLockScreenView(snapshot: entry.snapshot)
        default:
            HomeScreenWidgetView(snapshot: entry.snapshot, family: family)
        }
    }
}

struct AlwaysVisibleTodosWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetConstants.kind, provider: TodoProvider()) { entry in
            AlwaysVisibleTodosWidgetEntryView(entry: entry)
                .containerBackground(.background, for: .widget)
                .widgetURL(URL(string: "alwaysvisibletodos://list"))
        }
        .configurationDisplayName("Always Visible List")
        .description("Shows your current tasks and pinned note without any export step.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryInline,
            .accessoryRectangular
        ])
    }
}

private struct HomeScreenWidgetView: View {
    let snapshot: TodoSnapshot
    let family: WidgetFamily

    private var visibleTaskLimit: Int {
        switch family {
        case .systemSmall:
            return 3
        case .systemLarge:
            return 8
        default:
            return 5
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            header

            if snapshot.openItems.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("All clear")
                        .font(.headline)
                    Text(snapshot.note.isEmpty ? "Add a task in the app." : snapshot.note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(family == .systemSmall ? 2 : 4)
                }
            } else {
                ForEach(snapshot.openItems.prefix(visibleTaskLimit)) { item in
                    taskLine(item.title)
                }

                if snapshot.openItems.count > visibleTaskLimit {
                    Text("+ \(snapshot.openItems.count - visibleTaskLimit) more")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                if !snapshot.note.isEmpty && family != .systemSmall {
                    Divider()
                    Label(snapshot.note, systemImage: "note.text")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            Spacer(minLength: 0)
        }
        .padding()
    }

    private var header: some View {
        HStack {
            Label("Today", systemImage: "checklist")
                .font(.headline)

            Spacer()

            Text("\(snapshot.openItems.count)")
                .font(.caption.bold())
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.thinMaterial, in: Capsule())
                .accessibilityLabel("\(snapshot.openItems.count) open tasks")
        }
    }

    private func taskLine(_ title: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Image(systemName: "circle")
                .font(.caption2)
                .foregroundStyle(.secondary)

            Text(title)
                .font(.subheadline)
                .lineLimit(1)
        }
    }
}

private struct RectangularLockScreenView: View {
    let snapshot: TodoSnapshot

    private let maximumRows = 5

    private var visibleRows: [String] {
        guard !snapshot.openItems.isEmpty else {
            return [snapshot.note.isEmpty ? "Tap to add a task" : snapshot.note]
        }

        if snapshot.openItems.count <= maximumRows {
            return snapshot.openItems.map(\.title)
        }

        let visibleTaskCount = maximumRows - 1
        let visibleTasks = snapshot.openItems.prefix(visibleTaskCount).map(\.title)
        let hiddenTaskCount = snapshot.openItems.count - visibleTaskCount

        return visibleTasks + ["+ \(hiddenTaskCount) more"]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if snapshot.openItems.isEmpty {
                Text("All clear")
                    .font(.caption.bold())
                    .lineLimit(1)
            }

            ForEach(Array(visibleRows.enumerated()), id: \.offset) { _, row in
                Text(row)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        }
    }
}

private struct CircularLockScreenView: View {
    let snapshot: TodoSnapshot

    var body: some View {
        Gauge(value: completionRatio) {
            Image(systemName: "checklist")
        } currentValueLabel: {
            Text("\(snapshot.openItems.count)")
        }
        .gaugeStyle(.accessoryCircularCapacity)
    }

    private var completionRatio: Double {
        guard !snapshot.items.isEmpty else {
            return 1
        }

        return Double(snapshot.completedItems.count) / Double(snapshot.items.count)
    }
}

private extension TodoSnapshot {
    static let preview = TodoSnapshot(
        items: [
            TodoItem(title: "Call Alex"),
            TodoItem(title: "Buy coffee"),
            TodoItem(title: "Ship widget")
        ],
        note: "Keep the short list in sight."
    )

    var inlineSummary: String {
        if let firstOpenItem = openItems.first {
            return "\(openItems.count) open: \(firstOpenItem.title)"
        }

        if !note.isEmpty {
            return "All clear: \(note)"
        }

        return "All clear"
    }
}

#Preview(as: .systemSmall) {
    AlwaysVisibleTodosWidget()
} timeline: {
    TodoEntry(date: Date(), snapshot: .preview)
}

#Preview(as: .accessoryRectangular) {
    AlwaysVisibleTodosWidget()
} timeline: {
    TodoEntry(date: Date(), snapshot: .preview)
}
