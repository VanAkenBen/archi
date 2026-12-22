import ArchimateCanvas
import Testing

/// L4 (FND-04): the first draw of the generated view, and a scripted scroll, zoom and drag.
/// Each test opens a window for a few seconds; it takes neither the keyboard nor the mouse.
/// The targets are for a release build: `swift test -c release`. They are checked against the
/// processor time of the main thread, so that a Mac that is busy with other work does not fail them.
@MainActor
@Suite(.serialized, .timeLimit(.minutes(2)))
struct CanvasBenchmarkTests {
    @Test func drawingView() async {
        await check(.drawingView)
    }

    @Test func layers() async {
        await check(.layers)
    }

    @Test func swiftUICanvas() async {
        await check(.swiftUICanvas)
    }

    private func check(_ candidate: SpikeCandidate) async {
        let result = await CanvasBenchmark.run(candidate)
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
