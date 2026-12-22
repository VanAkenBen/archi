import AppKit

/// L4 (FND-04): times the first draw of the generated view and a scripted scroll, zoom and drag.
/// It opens a window, because only a view on a display is drawn for real; the window takes no input.
@MainActor
public enum CanvasBenchmark {
    static let viewSize = CGSize(width: 1_400, height: 900)

    public static func run(_ candidate: SpikeCandidate, frames: Int = 120) async -> BenchmarkResult {
        let scene = SpikeScene.generated()
        let application = NSApplication.shared
        if application.activationPolicy() == .prohibited {
            // A test process is not an app yet; as an accessory it can show a window without a Dock icon.
            application.setActivationPolicy(.accessory)
        }
        let window = NSWindow(
            contentRect: CGRect(origin: CGPoint(x: 80, y: 80), size: viewSize),
            styleMask: [.titled], backing: .buffered, defer: false
        )
        window.title = "Canvas benchmark, \(candidate.title)"
        window.isReleasedWhenClosed = false
        window.orderFrontRegardless()
        let baseline = Footprint.current()
        let load = ProcessorLoad.now()
        let meter = FrameMeter()

        // First draw: from making the view until it has been on the display for three frames.
        let start = CACurrentMediaTime()
        _ = meter.takeFrame()
        let driver = makeDriver(candidate, model: SpikeCanvasModel(scene: scene))
        window.contentView = driver.view
        window.displayIfNeeded()
        CATransaction.flush()
        var firstDraw = CACurrentMediaTime() - start
        var firstDrawProcessor = meter.takeFrame().processor
        let settling = await measure(3, on: driver.view, meter: meter) { _ in }
        firstDraw += settling.costs.reduce(0) { $0 + $1.awake }
        firstDrawProcessor += settling.costs.reduce(0) { $0 + $1.processor }
        var memory = [Footprint.current() - baseline]

        // Scroll: across the diagram at 100%, 40 by 25 points a frame.
        let corner = CGPoint(x: viewSize.width / 2, y: viewSize.height / 2)
        driver.show(corner, zoom: 1)
        _ = await measure(3, on: driver.view, meter: meter) { _ in }
        let scroll = await measure(frames, on: driver.view, meter: meter) { frame in
            driver.show(CGPoint(x: corner.x + Double(frame + 1) * 40, y: corner.y + Double(frame + 1) * 25), zoom: 1)
        }
        memory.append(Footprint.current() - baseline)

        // Zoom: from 25% to 400% around the middle of the diagram, in equal steps.
        let middle = CGPoint(x: scene.size.width / 2, y: scene.size.height / 2)
        driver.show(middle, zoom: 0.25)
        _ = await measure(3, on: driver.view, meter: meter) { _ in }
        let zoom = await measure(frames, on: driver.view, meter: meter) { frame in
            driver.show(middle, zoom: 0.25 * pow(16, Double(frame + 1) / Double(frames)))
        }
        memory.append(Footprint.current() - baseline)

        // Drag: the 50 boxes nearest to the middle at 100%, 3 by 2 points a frame.
        driver.show(middle, zoom: 1)
        let nearest = scene.boxes.indices.sorted {
            distance(scene.boxes[$0].frame, middle) < distance(scene.boxes[$1].frame, middle)
        }
        driver.select(Set(nearest.prefix(50)))
        _ = await measure(3, on: driver.view, meter: meter) { _ in }
        let drag = await measure(frames, on: driver.view, meter: meter) { _ in
            driver.moveSelection(by: CGSize(width: 3, height: 2))
        }
        memory.append(Footprint.current() - baseline)

        // At rest: two seconds later, when the caches for scrolling and zooming have been given back.
        _ = await measure(Int(2 * drag.framesPerSecond), on: driver.view, meter: meter) { _ in }
        let memoryAtRest = Footprint.current() - baseline

        window.close()
        return BenchmarkResult(
            candidate: candidate,
            firstDraw: firstDraw * 1_000, firstDrawProcessor: firstDrawProcessor * 1_000,
            scroll: scroll.timing, zoom: zoom.timing, drag: drag.timing,
            memoryAfterFirstDraw: memory[0], memoryPeak: memory.max() ?? 0, memoryAtRest: memoryAtRest,
            framesPerSecond: scroll.framesPerSecond,
            processorIdle: ProcessorLoad.now().idleShare(since: load)
        )
    }

    static func makeDriver(_ candidate: SpikeCandidate, model: SpikeCanvasModel) -> any CanvasDriver {
        switch candidate {
        case .drawingView, .layers: CanvasScrollView(candidate: candidate, model: model)
        case .swiftUICanvas: SwiftUICanvasState(model: model)
        }
    }

    private struct Measurement {
        var costs: [FrameMeter.Cost] = []
        var lateFrames = 0
        var framesPerSecond = 0.0

        var timing: BenchmarkResult.Timing {
            BenchmarkResult.Timing(costs: costs, lateFrames: lateFrames)
        }
    }

    /// Runs `step` once per display frame and records what each step cost the main thread.
    private static func measure(
        _ frames: Int, on view: NSView, meter: FrameMeter, step: @escaping (Int) -> Void
    ) async -> Measurement {
        var measurement = Measurement()
        var frame = 0
        var lastTimestamp: CFTimeInterval?
        await FrameTicker().run(on: view) { link in
            // What the previous step cost, up to this frame.
            let cost = meter.takeFrame()
            if frame > 0 {
                measurement.costs.append(cost)
                if let lastTimestamp, link.timestamp - lastTimestamp > 1.5 * link.duration {
                    measurement.lateFrames += 1
                }
            }
            lastTimestamp = link.timestamp
            measurement.framesPerSecond = 1 / link.duration
            guard frame < frames else { return false }
            step(frame)
            frame += 1
            return true
        }
        return measurement
    }

    private static func distance(_ frame: CGRect, _ point: CGPoint) -> Double {
        hypot(frame.midX - point.x, frame.midY - point.y)
    }
}
