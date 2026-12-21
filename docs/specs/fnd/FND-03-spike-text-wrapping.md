# FND-03 Spike: wrap text like the Java app

Milestone: M0 · Depends on: FND-02 · Introduces: the decision on text layout; reading of SWT font strings; the Mac font scaling

## 1. Goal

Find out, before RND-02 is written, how to break and place text so that a label wraps in the native app where it wraps in the Java app on a Mac. Nearly every object on every view has a label, and where it wraps is decided by Draw2D's wrapping rules on top of the system's font measurements, not by the file. This spike ends in a report and a decision, not in a finished feature. Code that proves the approach may stay for RND-02 to build on.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter TextWrapParity`. It prints, per corpus model, how many labels wrap exactly as in the Java app, and lists the ones that do not.
2. Open `docs/research/text-layout.md`. It answers the five questions of section 4 and ends with a recommendation and what it costs.
3. Open the three side-by-side pictures the report links to: the same view from the Java app and from the spike's drawing of its labels. Check a long label, a label in a narrow object, and a note with several paragraphs.

## 3. Data model

None that lasts beyond the spike, except:

- A value for an SWT font string (`1|Arial|8.0|0|WINDOWS|1|0|…|Arial`): name, height in points, style (bold, italic). The platform tail is kept as text so it can be written back unchanged.
- The Mac font scaling: height × 96/72 when the Java app's `fontScaling` setting is on.

## 4. Java reference

Read before starting: [diagram-engine.md §2 and §8](../../research/diagram-engine.md), [app-shell-and-ui.md §9](../../research/app-shell-and-ui.md).

- Where Archi uses Draw2D's flow text: `…/editor/diagram/figures/AbstractTextControlContainerFigure.java`, `…/figures/diagram/NoteFigure.java`, `…/figures/connections/AbstractDiagramConnectionFigure.java`, `…/sketch/figures/StickyFigure.java`.
- Placement: `…/editor/diagram/figures/TextPositionDelegate.java`.
- Fonts: `…/editor/ui/FontFactory.java` (the default view font, Lucida Grande 9 scaled to 12 on the Mac, and the scaling) and the settings `defaultViewFont`, `fontScaling` and `archimateFigureWordWrapStyle`.
- Draw2D itself (`TextFlow`, `FlowPage`, `ParagraphTextLayout`, `FlowUtilities`) is not in this repo. Read it in the GEF 3.29 fork that Archi builds against (`com.archimatetool.editor.product/archi.target`).

The five questions:

1. **The oracle.** How do we learn where the Java app breaks a given label: from the reference pictures, or by running Draw2D's own layout from the libraries inside the released app in a small harness that prints the lines? The second is exact; find out whether it is workable.
2. **Measuring.** Which Core Text measurement gives the widths SWT gets on a Mac, for the same font and size, including the scaling and the rounding to whole pixels?
3. **Breaking.** Do we carry over Draw2D's breaking rules onto Core Text measurements, or does Core Text's own line breaking give the same lines often enough? What does each cost?
4. **Missing fonts.** Files written on Windows name fonts a Mac may not have (Segoe UI). What does the Java app draw then, and how do we get the same?
5. **Placing.** Line height, the four-pixel margins, and top, centre and bottom placement: does the first line land on the same pixel row?

## 5. UI on macOS

None. The spike draws labels into pictures for the report.

## 6. Automation

None.

## 7. File compatibility

A font string we read is written back exactly as it was, whatever platform wrote it.

## 8. Localization

None.

## 9. Tests

- L1 Unit: reading and writing back the font strings found in the corpus; the scaling.
- L2 Parity, `TextWrapParity`: every label on the ArchiMate views of the corpus that the Java app wraps over more than one line breaks into the same lines. The goal is 99% of labels; the report lists every exception with its cause. If the goal is out of reach, the report says what is reachable and what a user would notice.

## 10. Done when

`docs/research/text-layout.md` is merged to the local `dev` with a recommendation, the owner has decided on it (a new decision in research §8), and RND-02's row in PLAN.md is adjusted if the decision changes its size.
