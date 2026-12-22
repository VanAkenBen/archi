import Foundation

/// What the benchmark measured for one candidate. Times are in milliseconds, memory in bytes.
public struct BenchmarkResult: Sendable {
    /// The main-thread time per frame of one scripted interaction.
    public struct Timing: Sendable {
        public let median: Double
        public let percentile95: Double
        public let worst: Double
        public let frames: Int
        /// Frames that the display showed later than its own rhythm.
        public let lateFrames: Int

        init(samples: [Double], lateFrames: Int) {
            let sorted = samples.sorted()
            median = sorted.isEmpty ? 0 : sorted[sorted.count / 2]
            percentile95 = sorted.isEmpty ? 0 : sorted[min(sorted.count * 95 / 100, sorted.count - 1)]
            worst = sorted.last ?? 0
            frames = sorted.count
            self.lateFrames = lateFrames
        }

        var summary: String {
            "median \(BenchmarkResult.text(median)) ms, 95% \(BenchmarkResult.text(percentile95)) ms, "
                + "worst \(BenchmarkResult.text(worst)) ms, \(lateFrames) of \(frames) late"
        }
    }

    public let candidate: SpikeCandidate
    public let firstDraw: Double
    public let scroll: Timing
    public let zoom: Timing
    public let drag: Timing
    /// Memory in use after the first draw, and the most seen after any of the three scripts.
    public let memoryAfterFirstDraw: Int
    public let memoryPeak: Int
    public let framesPerSecond: Double

    public var summary: String {
        let megabyte = 1_048_576.0
        return """
        \(candidate.title) (display at \(Self.text(framesPerSecond, digits: 0)) frames a second)
          first draw: \(Self.text(firstDraw)) ms
          scroll:     \(scroll.summary)
          zoom:       \(zoom.summary)
          drag:       \(drag.summary)
          memory:     \(Self.text(Double(memoryAfterFirstDraw) / megabyte)) MB after the first draw, \
        \(Self.text(Double(memoryPeak) / megabyte)) MB at most
        """
    }

    /// The same text on every Mac, whatever its region writes for a decimal point.
    private static func text(_ value: Double, digits: Int = 1) -> String {
        value.formatted(.number.precision(.fractionLength(digits)).locale(Locale(identifier: "en_US")))
    }
}
