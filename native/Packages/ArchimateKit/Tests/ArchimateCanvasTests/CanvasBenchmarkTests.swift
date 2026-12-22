import ArchimateCanvas
import Testing

/// L4 (FND-04): the first draw of the generated view, and a scripted scroll, zoom and drag.
/// The test opens a window for a few seconds; it takes neither the keyboard nor the mouse.
/// The targets are for a release build: `swift test -c release`. They are checked against the
/// processor time of the main thread, which a Mac that is busy with other work disturbs less than
/// the clock. Zoom is at the edge: it can still fail on a completely busy Mac (canvas-technology.md §3).
@MainActor
@Suite(.timeLimit(.minutes(2)))
struct CanvasBenchmarkTests {
    @Test func drawingView() async {
        let result = await CanvasBenchmark.run()
        print(result.summary)
        #expect(result.firstDrawProcessor < 200, "The first draw took \(result.firstDrawProcessor) ms")
        for (name, timing) in [("scroll", result.scroll), ("zoom", result.zoom), ("drag", result.drag)] {
            #expect(
                timing.processorPercentile95 < 16,
                "\(name): 95 of 100 frames took up to \(timing.processorPercentile95) ms"
            )
        }
    }
}
