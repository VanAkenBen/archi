import Foundation

/// What the benchmark measured for one candidate. Times are in milliseconds, memory in bytes.
public struct BenchmarkResult: Sendable {
    /// The cost per frame of one scripted interaction, on the main thread.
    public struct Timing: Sendable {
        /// Time by the clock: what a person at the Mac gets.
        public let median: Double
        public let percentile95: Double
        public let worst: Double
        /// Processor time: what the candidate itself costs, also when the Mac is busy with other work.
        public let processorMedian: Double
        public let processorPercentile95: Double
        public let frames: Int
        /// Frames that the display showed later than its own rhythm.
        public let lateFrames: Int

        init(costs: [FrameMeter.Cost], lateFrames: Int) {
            let awake = costs.map { $0.awake * 1_000 }.sorted()
            let processor = costs.map { $0.processor * 1_000 }.sorted()
            median = Self.percentile(50, of: awake)
            percentile95 = Self.percentile(95, of: awake)
            worst = awake.last ?? 0
            processorMedian = Self.percentile(50, of: processor)
            processorPercentile95 = Self.percentile(95, of: processor)
            frames = costs.count
            self.lateFrames = lateFrames
        }

        var summary: String {
            "median \(BenchmarkResult.text(median)) ms, 95% \(BenchmarkResult.text(percentile95)) ms, "
                + "worst \(BenchmarkResult.text(worst)) ms, \(lateFrames) of \(frames) late; "
                + "processor time median \(BenchmarkResult.text(processorMedian)) ms, "
                + "95% \(BenchmarkResult.text(processorPercentile95)) ms"
        }

        private static func percentile(_ percent: Int, of sorted: [Double]) -> Double {
            sorted.isEmpty ? 0 : sorted[min(sorted.count * percent / 100, sorted.count - 1)]
        }
    }

    public let candidate: SpikeCandidate
    /// By the clock, and in processor time of the main thread.
    public let firstDraw: Double
    public let firstDrawProcessor: Double
    public let scroll: Timing
    public let zoom: Timing
    public let drag: Timing
    /// Memory in use after the first draw, the most seen after any of the three scripts,
    /// and two seconds after the last one.
    public let memoryAfterFirstDraw: Int
    public let memoryPeak: Int
    public let memoryAtRest: Int
    public let framesPerSecond: Double
    /// The share of the run in which the Mac's processor had nothing else to do, from 0 to 1.
    public let processorIdle: Double

    public var summary: String {
        let megabyte = 1_048_576.0
        return """
        \(candidate.title) (display at \(Self.text(framesPerSecond, digits: 0)) frames a second, \
        processor \(Self.text(processorIdle * 100, digits: 0))% idle during the run)
          first draw: \(Self.text(firstDraw)) ms; processor time \(Self.text(firstDrawProcessor)) ms
          scroll:     \(scroll.summary)
          zoom:       \(zoom.summary)
          drag:       \(drag.summary)
          memory:     \(Self.text(Double(memoryAfterFirstDraw) / megabyte)) MB after the first draw, \
        \(Self.text(Double(memoryPeak) / megabyte)) MB at most, \
        \(Self.text(Double(memoryAtRest) / megabyte)) MB two seconds after the last script
        """
    }

    /// The same text on every Mac, whatever its region writes for a decimal point.
    private static func text(_ value: Double, digits: Int = 1) -> String {
        value.formatted(.number.precision(.fractionLength(digits)).locale(Locale(identifier: "en_US")))
    }
}
