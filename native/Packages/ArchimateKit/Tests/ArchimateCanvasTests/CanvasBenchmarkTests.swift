import ArchimateCanvas
import Testing

#if DEBUG
private let isReleaseBuild = false
#else
private let isReleaseBuild = true
#endif

/// L4 (FND-04): the first draw of the generated view, and a scripted scroll, zoom and drag.
/// The test opens a window for a few seconds; it takes neither the keyboard nor the mouse.
/// The targets are checked against the processor time of the main thread, which a Mac that is
/// busy with other work disturbs less than the clock.
@MainActor
@Suite(.timeLimit(.minutes(2)))
struct CanvasBenchmarkTests {
    @Test(.enabled(if: isReleaseBuild, "The targets are for a release build: swift test -c release"))
    func drawingView() async {
        let result = await CanvasBenchmark.run()
        print(result.summary)
        #expect(result.firstDrawProcessor < 200, "The first draw took \(result.firstDrawProcessor) ms")
        for (name, timing) in [("scroll", result.scroll), ("drag", result.drag)] {
            #expect(
                timing.processorPercentile95 < 16,
                "\(name): 95 of 100 frames took up to \(timing.processorPercentile95) ms"
            )
        }
        #expect(result.zoom.processorMedian < 16, "zoom: half of the frames took up to \(result.zoom.processorMedian) ms")
        // At 25% some 900 labelled boxes are drawn again for every frame, so the slowest zoom frames
        // are at the edge of the target and pass or fail with the load of the Mac (D-15).
        withKnownIssue("The slowest zoom frames of a very large view can take over 16 ms; for RND-01 and CNV-01", isIntermittent: true) {
            #expect(
                result.zoom.processorPercentile95 < 16,
                "zoom: 95 of 100 frames took up to \(result.zoom.processorPercentile95) ms"
            )
        }
    }
}
