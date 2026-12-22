import Darwin

/// How busy the Mac's processor is as a whole, to say under which conditions a measurement was taken.
struct ProcessorLoad {
    private let busy: UInt64
    private let idle: UInt64

    /// The processor's counters since the Mac started.
    static func now() -> ProcessorLoad {
        var info = host_cpu_load_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info_data_t>.size / MemoryLayout<integer_t>.size)
        let result = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return ProcessorLoad(busy: 0, idle: 0) }
        let ticks = info.cpu_ticks
        return ProcessorLoad(busy: UInt64(ticks.0) + UInt64(ticks.1) + UInt64(ticks.3), idle: UInt64(ticks.2))
    }

    /// The share of the time since `start` in which the processor had nothing to do, from 0 to 1.
    func idleShare(since start: ProcessorLoad) -> Double {
        let idle = Double(self.idle - start.idle)
        let total = idle + Double(busy - start.busy)
        return total > 0 ? idle / total : 0
    }
}
