# FND-04 Spike: canvas technology and speed

Milestone: M0 · Depends on: FND-01 · Introduces: the decision on how the diagram view is built; a drawing benchmark with 2,000 objects

## 1. Goal

Choose how the diagram view is built before RND-01 and CNV-01 depend on it. The proposed default (P6) is one AppKit view that draws with Core Graphics and Core Text, hosted in SwiftUI. This spike measures it against two alternatives on a view far larger than people normally draw, and checks the things that are hardest to add afterwards. It ends in a report and a decision. Only the benchmark stays.

## 2. Click-through test

1. In Xcode, run the scheme `CanvasSpike`. A window shows a generated view with 2,000 boxes with labels and 3,000 lines.
2. Choose each candidate from the toolbar in turn. For each: scroll with two fingers, pinch to zoom from 25% to 400%, select 50 boxes with a marquee and drag them. The overlay shows the time per frame.
3. Double-click a box: its name becomes editable in place, in the box's font, at the current zoom.
4. Turn on VoiceOver and move through three boxes: each is announced with its name.
5. Open `docs/research/canvas-technology.md`: the measurements per candidate, what each could not do, and a recommendation.

## 3. Data model

None. The generated view is made in memory with a fixed seed; it does not use the model types, which do not exist yet.

## 4. Java reference

Nothing is ported. What the chosen technology must be able to carry, from [diagram-engine.md](../../research/diagram-engine.md):

- Zoom from 25% to 800% with sharp text and lines at every level (§1).
- Objects nested in objects, with connections always drawn above all objects (§4).
- Feedback while dragging: handles, a marquee, alignment guides, a highlight on the drop target (§4, §7).
- Editing a name in place with a native text field (§4).
- The same drawing code for the screen, PNG, PDF and printing (§6).
- Line jumps, which compare every connection with every other (§3, §7).

Candidates:

- **A.** One AppKit view that draws everything in its draw method, redrawing only the changed area; selection and drag feedback in separate layers on top.
- **B.** One layer per object with cached content, connections in their own layer.
- **C.** SwiftUI's `Canvas`.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building this UI, and `ios-accessibility` for step 4.

A spike window only: the generated view, a picker for the candidate, the frame-time overlay. It is not a design for the real canvas.

## 6. Automation

None.

## 7. File compatibility

None.

## 8. Localization

None; the spike window is not shipped.

## 9. Tests

- L4 Performance, kept for the chosen candidate only: the first draw of the generated view, and a scripted scroll, zoom and drag. Targets on this Mac: first draw under 200 ms; scroll, zoom and drag under 16 ms per frame.
- The report records, per candidate: the four timings, memory in use, and yes or no for in-place editing, VoiceOver elements, sharp zoom, and drawing to PDF with the same code.

## 10. Done when

`docs/research/canvas-technology.md` is merged to the local `dev` with a recommendation and the owner has decided on it (a new decision in research §8, replacing P6). The `CanvasSpike` scheme and the candidates that lost are removed on the same branch before it is merged; the benchmark for the chosen one stays.
