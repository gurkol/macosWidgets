import WidgetKit
import SwiftUI

struct SystemStatsEntry: TimelineEntry {
    let date: Date
    let cpuUsage: Double
    let ramUsage: Double
    let diskUsage: Double
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SystemStatsEntry {
        SystemStatsEntry(date: Date(), cpuUsage: 0, ramUsage: 0, diskUsage: 0)
    }

    func getSnapshot(in context: Context, completion: @escaping (SystemStatsEntry) -> Void) {
        let monitor = SystemMonitor()
        monitor.startMonitoring()

        // Give it a moment to collect data
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let entry = SystemStatsEntry(
                date: Date(),
                cpuUsage: monitor.cpuUsage,
                ramUsage: monitor.ramUsage,
                diskUsage: monitor.diskUsage
            )
            monitor.stopMonitoring()
            completion(entry)
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SystemStatsEntry>) -> Void) {
        let monitor = SystemMonitor()
        monitor.startMonitoring()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let entry = SystemStatsEntry(
                date: Date(),
                cpuUsage: monitor.cpuUsage,
                ramUsage: monitor.ramUsage,
                diskUsage: monitor.diskUsage
            )
            monitor.stopMonitoring()

            // Update every 5 seconds
            let nextUpdate = Calendar.current.date(byAdding: .second, value: 5, to: Date())!
            let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
            completion(timeline)
        }
    }
}

struct SystemMonitorWidgetEntryView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        default:
            MediumWidgetView(entry: entry)
        }
    }
}

struct SmallWidgetView: View {
    let entry: SystemStatsEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("System")
                .font(.headline)
                .fontWeight(.bold)

            Spacer()

            StatRow(icon: "cpu", value: entry.cpuUsage, color: .blue)
            StatRow(icon: "memorychip", value: entry.ramUsage, color: .green)
            StatRow(icon: "internaldrive", value: entry.diskUsage, color: .orange)
        }
        .padding()
        .containerBackground(for: .widget) {
            Color.clear
        }
    }
}

struct MediumWidgetView: View {
    let entry: SystemStatsEntry

    var body: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Text("System Monitor")
                    .font(.headline)
                    .fontWeight(.bold)

                Spacer()

                DetailedStatRow(icon: "cpu", label: "CPU", value: entry.cpuUsage, color: .blue)
                DetailedStatRow(icon: "memorychip", label: "RAM", value: entry.ramUsage, color: .green)
                DetailedStatRow(icon: "internaldrive", label: "Disk", value: entry.diskUsage, color: .orange)
            }

            VStack(spacing: 12) {
                CircularProgressView(value: entry.cpuUsage, color: .blue)
                CircularProgressView(value: entry.ramUsage, color: .green)
                CircularProgressView(value: entry.diskUsage, color: .orange)
            }
        }
        .padding()
        .containerBackground(for: .widget) {
            Color.clear
        }
    }
}

struct LargeWidgetView: View {
    let entry: SystemStatsEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("System Monitor")
                .font(.title2)
                .fontWeight(.bold)

            Spacer()

            VStack(spacing: 15) {
                LargeStatRow(icon: "cpu", label: "CPU Usage", value: entry.cpuUsage, color: .blue)
                LargeStatRow(icon: "memorychip", label: "RAM Usage", value: entry.ramUsage, color: .green)
                LargeStatRow(icon: "internaldrive", label: "Disk Usage", value: entry.diskUsage, color: .orange)
            }

            Spacer()

            Text("Updated: \(entry.date, style: .time)")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
        .containerBackground(for: .widget) {
            Color.clear
        }
    }
}

struct StatRow: View {
    let icon: String
    let value: Double
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(color)
                .frame(width: 16)

            Text("\(Int(value))%")
                .font(.system(size: 14, weight: .semibold))
        }
    }
}

struct DetailedStatRow: View {
    let icon: String
    let label: String
    let value: Double
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color)
                .frame(width: 20)

            Text(label)
                .font(.system(size: 13))

            Spacer()

            Text("\(Int(value))%")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(color)
        }
    }
}

struct LargeStatRow: View {
    let icon: String
    let label: String
    let value: Double
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(label)
                    .font(.system(size: 16, weight: .medium))
                Spacer()
                Text("\(Int(value))%")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(color)
            }

            ProgressView(value: value, total: 100)
                .tint(color)
                .scaleEffect(x: 1, y: 1.5, anchor: .center)
        }
    }
}

struct CircularProgressView: View {
    let value: Double
    let color: Color

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: 6)

            Circle()
                .trim(from: 0, to: value / 100)
                .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))

            Text("\(Int(value))%")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(color)
        }
        .frame(width: 50, height: 50)
    }
}

struct SystemMonitorWidget: Widget {
    let kind: String = "SystemMonitorWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            SystemMonitorWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("System Monitor")
        .description("Monitor CPU, RAM, and Disk usage")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

#Preview(as: .systemSmall) {
    SystemMonitorWidget()
} timeline: {
    SystemStatsEntry(date: .now, cpuUsage: 45, ramUsage: 67, diskUsage: 82)
}

#Preview(as: .systemMedium) {
    SystemMonitorWidget()
} timeline: {
    SystemStatsEntry(date: .now, cpuUsage: 45, ramUsage: 67, diskUsage: 82)
}

#Preview(as: .systemLarge) {
    SystemMonitorWidget()
} timeline: {
    SystemStatsEntry(date: .now, cpuUsage: 45, ramUsage: 67, diskUsage: 82)
}
