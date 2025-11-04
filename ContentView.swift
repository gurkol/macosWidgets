import SwiftUI

struct ContentView: View {
    @StateObject private var systemMonitor = SystemMonitor()

    var body: some View {
        VStack(spacing: 20) {
            Text("System Monitor")
                .font(.largeTitle)
                .fontWeight(.bold)

            VStack(alignment: .leading, spacing: 15) {
                SystemInfoRow(
                    icon: "cpu",
                    label: "CPU Usage",
                    value: "\(Int(systemMonitor.cpuUsage))%",
                    color: .blue
                )

                SystemInfoRow(
                    icon: "memorychip",
                    label: "RAM Usage",
                    value: "\(Int(systemMonitor.ramUsage))%",
                    color: .green
                )

                SystemInfoRow(
                    icon: "internaldrive",
                    label: "Disk Usage",
                    value: "\(Int(systemMonitor.diskUsage))%",
                    color: .orange
                )
            }
            .padding()
            .background(Color.secondary.opacity(0.1))
            .cornerRadius(10)
        }
        .padding()
        .frame(minWidth: 300, minHeight: 250)
        .onAppear {
            systemMonitor.startMonitoring()
        }
        .onDisappear {
            systemMonitor.stopMonitoring()
        }
    }
}

struct SystemInfoRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 30)

            Text(label)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(value)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
        .font(.system(size: 16))
    }
}

#Preview {
    ContentView()
}
