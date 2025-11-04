import Foundation
import Combine

class SystemMonitor: ObservableObject {
    @Published var cpuUsage: Double = 0.0
    @Published var ramUsage: Double = 0.0
    @Published var diskUsage: Double = 0.0

    private var timer: Timer?

    func startMonitoring() {
        updateStats()
        timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.updateStats()
        }
    }

    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }

    private func updateStats() {
        self.cpuUsage = getCPUUsage()
        self.ramUsage = getRAMUsage()
        self.diskUsage = getDiskUsage()
    }

    // MARK: - CPU Usage
    private func getCPUUsage() -> Double {
        var totalUsageOfCPU: Double = 0.0
        var threadsList = UnsafeMutablePointer<thread_act_t>(bitPattern: 0)
        var threadsCount = mach_msg_type_number_t(0)
        let threadsResult = withUnsafeMutablePointer(to: &threadsList) {
            return $0.withMemoryRebound(to: thread_act_array_t?.self, capacity: 1) {
                task_threads(mach_task_self_, $0, &threadsCount)
            }
        }

        if threadsResult == KERN_SUCCESS, let threadsList = threadsList {
            for index in 0..<threadsCount {
                var threadInfo = thread_basic_info()
                var threadInfoCount = mach_msg_type_number_t(THREAD_INFO_MAX)
                let infoResult = withUnsafeMutablePointer(to: &threadInfo) {
                    $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                        thread_info(threadsList[Int(index)], thread_flavor_t(THREAD_BASIC_INFO), $0, &threadInfoCount)
                    }
                }

                guard infoResult == KERN_SUCCESS else {
                    continue
                }

                let threadBasicInfo = threadInfo
                if threadBasicInfo.flags & TH_FLAGS_IDLE == 0 {
                    totalUsageOfCPU += (Double(threadBasicInfo.cpu_usage) / Double(TH_USAGE_SCALE)) * 100.0
                }
            }

            vm_deallocate(mach_task_self_, vm_address_t(UInt(bitPattern: threadsList)), vm_size_t(Int(threadsCount) * MemoryLayout<thread_t>.stride))
        }

        return min(totalUsageOfCPU, 100.0)
    }

    // MARK: - RAM Usage
    private func getRAMUsage() -> Double {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size) / 4

        let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
            }
        }

        if kerr == KERN_SUCCESS {
            let usedMemory = Double(info.resident_size)
            let totalMemory = Double(ProcessInfo.processInfo.physicalMemory)
            return (usedMemory / totalMemory) * 100.0
        }

        // Alternative method using vm_statistics
        var vmStats = vm_statistics64()
        var vmStatsSize = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.stride / MemoryLayout<integer_t>.stride)

        let result = withUnsafeMutablePointer(to: &vmStats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(vmStatsSize)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &vmStatsSize)
            }
        }

        if result == KERN_SUCCESS {
            let totalMemory = Double(ProcessInfo.processInfo.physicalMemory)
            let freeMemory = Double(vmStats.free_count) * Double(vm_kernel_page_size)
            let usedMemory = totalMemory - freeMemory
            return (usedMemory / totalMemory) * 100.0
        }

        return 0.0
    }

    // MARK: - Disk Usage
    private func getDiskUsage() -> Double {
        let fileManager = FileManager.default

        do {
            let systemAttributes = try fileManager.attributesOfFileSystem(forPath: NSHomeDirectory())

            if let totalSpace = systemAttributes[.systemSize] as? NSNumber,
               let freeSpace = systemAttributes[.systemFreeSize] as? NSNumber {
                let total = totalSpace.doubleValue
                let free = freeSpace.doubleValue
                let used = total - free
                return (used / total) * 100.0
            }
        } catch {
            print("Error getting disk usage: \(error)")
        }

        return 0.0
    }
}
