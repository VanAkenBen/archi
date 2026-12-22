# Canvas technology

Report of 2026-12-22 for FND-04. Three ways to build the diagram view were built side by side and measured on a generated view of 2,000 boxes and 3,000 lines, far more than people normally draw. What is marked *Checked* was run on this Mac with the command or the steps shown; what was not looked at is marked *Not checked*.

**Recommendation: candidate A,** one AppKit view that draws with Core Graphics and Core Text, hosted in SwiftUI. That is the proposed default P6. The reasons are in §6.

**Decided on 2026-12-22: candidate A (D-15).** The candidates that lost and the `CanvasSpike` scheme were then removed (§7). The commands below that name candidate B or C, the scheme or the files of the three candidates run on commit `e67a70dc2`, the last one that holds all three.

## 1. The three candidates

All three show the same generated view, take the same mouse and trackpad input, and are chosen from the toolbar of the `CanvasSpike` scheme. Labels use the system font at its standard size (D-12, D-14), which is 13 points on this Mac.

- **A, one view.** An `NSView` the size of the diagram inside an `NSScrollView`. Its draw method draws the boxes and lines that touch the area AppKit asks for. The selection outline and the marquee are two layers on top. Scrolling and pinch to zoom are the scroll view's own.
- **B, layers.** The same scroll view, with one layer per box that keeps a picture of the box, and one shape layer above them for all lines. Moving a box moves its layer. Only boxes near the visible area hold a picture, at the current zoom; a picture of every box would come to about 200 MB at 100% (2,000 × 240 × 110 pixels × 4 bytes, calculated).
- **C, SwiftUI's `Canvas`.** SwiftUI has no two-finger scrolling outside a `ScrollView`, so the scroll view holds an empty view the size of the diagram and a canvas the size of the window behind it draws what the scroll view shows, again on every change.

A and B share their drawing code (`SceneRenderer`: Core Graphics and Core Text), their mouse handling, their text field and their accessibility elements; they differ in how the picture gets on screen. C draws with SwiftUI's own `GraphicsContext` and `Text`.

## 2. How it was measured

- **This Mac:** Mac mini (Mac16,10), Apple M4, 24 GB, macOS 27.3, Xcode 27.3, one 5K display at 60 frames a second.
- **The view:** 2,000 boxes of 120 by 55 points on a grid of 50 columns, each moved a little; 3,000 lines, 19 in 20 between boxes at most two cells apart; 10,080 by 4,480 points; always the same (fixed seed).
- **The benchmark** (`CanvasBenchmark`) opens a window with a view of 1,400 by 900 points and runs, per candidate:
  - *first draw:* from making the view until it has been on the display for three frames;
  - *scroll:* 120 frames across the diagram at 100%, 40 by 25 points a frame;
  - *zoom:* 120 frames from 25% to 400%, each frame 2.3% larger, around the middle of the diagram;
  - *drag:* the 50 boxes nearest to the middle, 120 frames of 3 by 2 points.
- **Time per frame** is the time the main thread is busy for one frame of the display: from the moment its run loop wakes up to the moment it sleeps again, which is after Core Animation has sent the frame off. It is given twice: by the clock, and as processor time of the main thread. *Not checked:* what the window server does with a frame afterwards (putting layers together, drawing B's shape layer); no tool was run for that.
- **Memory** is what the system charges to the process (`phys_footprint`, the Memory column of Activity Monitor), minus what the process used before the view was made.
- **Release build.** The window takes neither the keyboard nor the mouse.

```bash
swift test -c release --package-path native/Packages/ArchimateKit --filter CanvasBenchmarkTests/drawingView
swift test -c release --package-path native/Packages/ArchimateKit --filter CanvasBenchmarkTests/layers
swift test -c release --package-path native/Packages/ArchimateKit --filter CanvasBenchmarkTests/swiftUICanvas
```

Each command prints the numbers of one candidate, in its own process, and says how idle the Mac's processor was meanwhile. **That matters here:** while this report was made, other work (builds in other sessions) kept this Mac's processor busy, most of the time completely. A busy Mac makes every number worse, the clock time most. No run on a quiet Mac could be had, so a rerun on a quiet Mac will give lower numbers. The order of the three candidates was the same in every run.

## 3. Measurements

*Checked*, with the three commands above: four runs per candidate on the code as it is on the branch. In all twelve the processor was 0 to 2% idle. Each cell gives the lowest and the highest of the four runs. Times are in milliseconds; "95%" is the time that 95 of 100 frames stayed under.

| | A, one view | B, layers | C, SwiftUI canvas |
|---|---|---|---|
| First draw, by the clock | 45–126 | 36–72 | 94–129 |
| First draw, processor time | 40–71 | 34–49 | 56–82 |
| Scroll, median per frame, by the clock | 3.5–4.8 | 1.5–2.1 | 5.8–12.0 |
| Scroll, median per frame, processor time | 2.7–3.4 | 1.4–1.7 | 5.7–11.3 |
| Scroll, 95%, processor time | 3.5–5.4 | 3.3–3.9 | 12.2–16.0 |
| Zoom, median per frame, by the clock | 6.5–9.4 | 17.5–22.1 | 12.3–17.6 |
| Zoom, median per frame, processor time | 3.9–5.8 | 13.9–18.7 | 11.6–16.1 |
| Zoom, 95%, by the clock | 31–37 | 37–44 | 66–117 |
| Zoom, 95%, processor time | 18.6–19.5 | 34.7–40.8 | 63.5–112.4 |
| Zoom, frames shown late, of 120 | 8–13 | 19–42 | 32–38 |
| Drag, median per frame, by the clock | 1.5–2.2 | 1.3–2.3 | 4.7–7.5 |
| Drag, median per frame, processor time | 1.1–1.5 | 1.2–2.1 | 4.7–7.1 |
| Drag, 95%, processor time | 2.0–2.3 | 2.5–2.8 | 9.5–14.8 |
| Memory after the first draw | 45 MB | 23 MB | 93 MB |
| Memory at most | 266–276 MB | 253–301 MB | 147–148 MB |
| Memory two seconds after the last script | 98–123 MB | 47–49 MB | 47–50 MB |

Earlier in the session the processor was 18 to 30% idle for four runs of A and 13 and 22% for two runs of B, on the same code for these two. A then measured: scroll median 3.0–3.4 (processor time 2.3–2.6), zoom median 5.1–6.2 (3.0–4.0), zoom 95% 24–27 by the clock and 14.5–15.6 in processor time, drag median 1.2–1.5 (0.9–1.0). B: scroll median 0.9–1.1, zoom median 12.3–16.2 (11.7–11.9), zoom 95% 27.2–32.8 in processor time, drag median 0.9–1.0. C was changed after its runs of that moment (its labels and its elements for VoiceOver), so it has no numbers to set beside these.

The targets of the spec are a first draw under 200 ms, and scroll, zoom and drag under 16 ms per frame.

- **First draw:** all three are far under 200 ms.
- **Scroll and drag:** the median of all three is far under 16 ms. B is the cheapest, because it only moves layers; C the dearest, because it draws everything in view again for every frame, and on this busy Mac its slower frames came close to 16 ms. In every script of every candidate one or two single frames took longer, mostly the first; the command prints the worst frame.
- **Zoom is where they differ, and none passes it in full.** The script starts at 25%, where about 900 boxes with their labels are in view, and every frame draws all of them again at a new size. A's median is well under 16 ms, but its slowest frames, the first ones, are over it by the clock. B's median is itself around 16 ms, because every picture in view is made again at every step. C's slowest frames take two to three times as long as A's.
- The test checks the targets against processor time, which a busy Mac disturbs less than the clock. By that measure A is at the edge on zoom and nowhere else: 14.5 to 15.6 ms with part of the processor idle, which passes, and 18.6 to 19.5 ms on the completely busy Mac of the table, which fails. B and C failed on zoom in every run.
- **Memory:** A and B both reach 250 to 300 MB at their peak, and give most of it back within two seconds. C stays lowest at its peak and is highest after the first draw. *Not checked:* where the peaks come from. A's scrolling and B's pictures at 400%, which are eight times the size in pixels, are the likely causes.

*Not checked:* a pinch on a trackpad. It cannot be made from a test. AppKit's own zoom gesture, which A and B use, is expected to scale the picture that is there and draw it again when the fingers lift; B is built to do the same for its layers. Whether that holds, and how each candidate feels, is step 2 of the click-through.

## 4. Yes or no

| | A, one view | B, layers | C, SwiftUI canvas |
|---|---|---|---|
| Editing a name in place | Yes | Yes | Partly |
| Elements for VoiceOver | Yes, every box | Yes, every box | Yes, the boxes in view |
| Sharp at every zoom | Yes | Yes | Yes |
| Drawing to PDF with the same code | Yes | No | Yes, with a catch |

How each answer was checked:

- **Editing in place.** A and B put a native text field over the box as a subview; the scroll view's zoom scales it, so it shows the label's font at the current zoom. It takes the keyboard and Return keeps the new name. *Checked* at 200% with mouse events made by the test, and at 100% with real input:

  ```bash
  swift test --package-path native/Packages/ArchimateKit --filter CanvasCapabilityTests
  xcodebuild test -workspace native/Archimate.xcworkspace -scheme CanvasSpike -destination 'platform=macOS' -derivedDataPath .derived
  ```

  The second command takes the keyboard and the mouse for a minute or two. *Not checked:* Escape, which should drop the change. In C a SwiftUI text field appears over the box, in the label's font scaled to the zoom, but after a real double-click it does not take the keyboard: what is typed does not arrive. Two ways of giving it the keyboard were tried; it does take it when editing is started from code. The UI test keeps this as an expected failure.
- **VoiceOver.** A and B give one accessibility element per box (2,000), with its name, its place on screen and whether it is selected. C's canvas has no elements of its own; it gets them for the boxes in view, built again on every change. *Checked* with the two commands above: the UI test reads the same accessibility tree as VoiceOver. *Not checked:* listening with VoiceOver itself, which is step 4 of the click-through.
- **Sharp zoom.** *Checked* by eye at 25%, 400% and 800% in a picture of the window, for each candidate (`drawingView`, `layers`, `swiftUICanvas`):

  ```bash
  xcodebuild build -workspace native/Archimate.xcworkspace -scheme CanvasSpike -configuration Release -destination 'platform=macOS' -derivedDataPath .derived
  open -n -g .derived/Build/Products/Release/CanvasSpike.app --args -candidate layers -zoom 8
  ```

  Text and lines are sharp in all three. B is only sharp because its code makes every picture again at the new size.
- **PDF.** A's draw method draws into a PDF context as it draws on screen: the file holds all 2,000 labels as text. B's layers hold pictures; rendered into a PDF they give no text at all, so a file needs other code than the screen, and so do B's lines, which are a shape layer on screen. C's canvas goes into a PDF through SwiftUI's `ImageRenderer`, also with all labels as text. *Checked* with the first command above (`drawsIntoAPDFAsText`, `layersDoNotDrawIntoAPDFAsText`). The catch for C is in §5.

## 5. What each could not do

**A**

- A whole picture at 25%, with some 900 labelled boxes, takes about as long as a frame in processor time and longer by the clock (§3). What to do about it is for RND-01 and CNV-01: leave out labels that are too small to read, or scale the picture while the zoom changes and draw it again when it stops. *Not checked.*
- Nothing else was found.

**B**

- Zoom: every picture in view is made again at every step.
- No PDF from the layers.
- More code than A for the same result: which layers hold a picture, at which size, when to free it.
- Whatever belongs to a line (ends, dashes, labels, line jumps) would have to become layers too, or be drawn by code like A's.

**C**

- **SwiftUI breaks labels differently from Core Text.** "Payment Function 103" is "Payment Function / 103" in A and B and "Payment / Function 103" in C. The Rendering package draws files and pictures with Core Graphics and may not import SwiftUI (specs README), so with C a label would break in one place on screen and in another in a PDF or PNG, unless C draws its text through Core Graphics after all. *Not checked:* how fast that is.
- **Everything in view is drawn again for every frame:** there is no changed area. It is the slowest of the three in scrolling and dragging, and in the slowest frames of zooming.
- **The keyboard after a double-click** (§4).
- **Two-finger scrolling needs a workaround** (§1), and it bit twice: the text field sat a toolbar's height too low and VoiceOver's elements were stacked instead of placed. Both were only found with real input and are fixed.
- **Tests:** SwiftUI does not answer to mouse events made by a test, so C can only be driven by UI tests, which take the keyboard and the mouse.

**Not built in the spike, for any candidate:** boxes inside boxes, alignment guides, a highlight on the drop target, line jumps, PNG, printing. For A these are more of what it already does: nested boxes are drawn in order by the same method, guides and highlights are layers like the selection, PNG and printing use the PDF path. *Not checked.*

## 6. Recommendation

**Candidate A: confirm P6.** The canvas is one AppKit view that draws with Core Graphics and Core Text, inside a scroll view, hosted in SwiftUI; selection and other feedback are layers on top; a name is edited with a native text field; VoiceOver gets one element per object.

- It is under the targets everywhere except at the smallest zooms, where it is at the edge, and it is the fastest of the three exactly there: a whole picture at a new zoom.
- It is the only one where the screen, a PDF and (later) a PNG are drawn by one piece of code, which DESIGN.md §5 asks for and which keeps a label breaking in the same place everywhere.
- Editing in place and VoiceOver work with standard AppKit parts, and can be tested without taking the keyboard and the mouse.
- It needed the least code: 17 lines of its own, against 117 for B, on top of the 366 lines they share; C has 318.

  ```bash
  cd native/Packages/ArchimateKit/Sources/ArchimateCanvas/Spike
  wc -l DrawingCanvasView.swift
  cat LayerCanvasView.swift BoxLayer.swift BoxLayerPainter.swift | wc -l
  cat InteractiveCanvasView.swift CanvasScrollView.swift LayerHostView.swift BoxAccessibilityElement.swift AppKitCanvas.swift | wc -l
  cat SwiftUICanvasState.swift SwiftUICanvasView.swift SceneCanvas.swift LabelEditor.swift SwiftUICanvasCandidate.swift | wc -l
  ```

B scrolls and drags a little faster, but both are far under the target in A too, and B pays for it with zoom, PDF and bookkeeping. C fits SwiftUI best on paper and worst in practice: slowest, a second text engine, and input that needed workarounds.

What the decision changes in PLAN.md: with A, nothing; RND-01 and CNV-01 already assume it. With B or C, RND-01 (how text and lines are drawn) and CNV-01 would have to be rewritten first.

One point to carry into RND-01 and CNV-01 whatever is chosen: a whole picture of some 900 labelled boxes takes about one frame to draw, so a zoom at 25% of a very large view is not smooth yet.

## 7. What stays after the decision

After D-15 the `CanvasSpike` scheme, its app and its UI tests, and candidates B and C were removed. What stays, in the `ArchimateCanvas` package under `Spike/`, until CNV-01 replaces the candidate with the real canvas and points the benchmark at it:

- the generated view and candidate A: `DrawingCanvasView` in its scroll view;
- the benchmark, `CanvasBenchmarkTests`;
- the checks of A's four answers, `CanvasCapabilityTests`. The spec keeps only the benchmark; these stay because nothing else checks the editing, the VoiceOver elements, the marquee and the PDF of the code that stays, and they take five seconds and neither the keyboard nor the mouse.

```bash
swift test -c release --package-path native/Packages/ArchimateKit --filter CanvasBenchmarkTests
swift test --package-path native/Packages/ArchimateKit --filter CanvasCapabilityTests
```

**How the benchmark behaves now.** It checks its targets in a release build only; a debug build, which a plain `swift test` makes, skips it and says why. It fails when the first draw takes over 200 ms of processor time, when 95 of 100 frames of scroll or drag take over 16 ms, or when the median frame of zoom does. The slowest frames of zoom (95 of 100 under 16 ms) are at the edge of the target and pass or fail with the load of the Mac (§3), so the test records them as a known issue that may or may not occur and does not fail on them. The owner asked for that check to be relaxed; the point itself goes to RND-01 and CNV-01 (D-15).

*Checked* after the removal:

- A plain `swift test --package-path native/Packages/ArchimateKit` passes: the benchmark is skipped, the four checks and the other tests of the package pass.
- The benchmark in a release build, three runs in a row with the processor 0% idle: all three pass, each with the known issue recorded. First draw 34.6–44.4 ms of processor time; scroll, 95%: 6.4–6.8 ms; drag, 95%: 2.0–2.2 ms; zoom, median: 4.7–6.5 ms; zoom, 95%: 17.5–19.5 ms.
